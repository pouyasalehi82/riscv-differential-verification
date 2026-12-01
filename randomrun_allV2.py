import os
import struct
import subprocess
import re
import shutil
from pathlib import Path


BOOT_BASE_ADDR = 0x00001000 
RISCV_DV_ROOT  = Path("/home/pouya/riscv-dv")
TEST_NAME      = "riscv_arithmetic_basic_test"
ISA            = "rv32im"
SIMULATOR      = "questa"

processor_base = Path("/home/pouya/riscv-dv/logspike/asm_test")
verilog_dir    = processor_base / "processor2"
compare_dir    = processor_base / "Compare"
other_dir      = processor_base / "Other"
log_dir        = processor_base / "LOGfiles"

memory_dat     = verilog_dir / "memory.dat"
data_dat       = verilog_dir / "data.dat"
pc_file        = verilog_dir / "pc.txt"
end_pc_file    = verilog_dir / "end_pc.txt"
processor_log  = verilog_dir / "file.txt"

compare_dir.mkdir(parents=True, exist_ok=True)
other_dir.mkdir(parents=True, exist_ok=True)
log_dir.mkdir(parents=True, exist_ok=True)

def normalize_aliases(line: str):
    
    s = line.rstrip("\r\n").strip()

    if ">>>>" in s or not s.startswith("core"):
        return None

    s = re.sub(r"\b(mret|sret|uret)\b", "system", s)

    if re.match(r"^core\s+\d+:\s+3\s+0x[0-9a-fA-F]+\s+\(0x30200073\)", s):
        s = re.match(r"^(core\s+\d+:\s+3\s+0x[0-9a-fA-F]+\s+\(0x30200073\))", s).group(1)

    m = re.match(r"^(core\s+\d+:\s+0x[0-9a-fA-F]+\s+\(0x[0-9a-fA-F]+\)\s+)(.*)$", s)
    if not m:
        return s

    prefix = m.group(1)
    asm    = m.group(2).strip()

    # ۱. Pseudo: li rd, imm  --> addi rd, zero, imm
    m2 = re.match(r"^li\s+(\S+),\s*(.+)$", asm)
    if m2:
        return f"{prefix}addi    {m2.group(1)}, zero, {m2.group(2)}"

    # ۲. Pseudo: mv rd, rs --> addi rd, rs, 0
    m2 = re.match(r"^mv\s+(\S+),\s*(\S+)$", asm)
    if m2:
        return f"{prefix}addi    {m2.group(1)}, {m2.group(2)}, 0"

    # ۳. Pseudo: jr rs--> jr rs
    m2 = re.match(r"^jr\s+(\S+)$", asm)
    if m2:
        return f"{prefix}jr      {m2.group(1)}"

    # ۴. Pseudo: ret--> jr ra
    if asm == "ret":
        return f"{prefix}jr      ra"

    # ۵. Pseudo: nop --> nop
    if asm == "nop":
        return f"{prefix}nop"

    # ۶. Pseudo: j offset --> jal pc + offset
    m2 = re.match(r"^j\s+(.+)$", asm)
    if m2:
        return f"{prefix}jal     {m2.group(1)}"

    # ۷. Pseudo: beqz rs, offset --> beq rs, zero, offset
    m2 = re.match(r"^beqz\s+(\S+),\s*(.+)$", asm)
    if m2:
        return f"{prefix}beq     {m2.group(1)}, zero, {m2.group(2)}"

    # ۸. Pseudo: bnez rs, offset --> bne rs, zero, offset
    m2 = re.match(r"^bnez\s+(\S+),\s*(.+)$", asm)
    if m2:
        return f"{prefix}bne     {m2.group(1)}, zero, {m2.group(2)}"

    m2 = re.match(r"^csrw\s+(\S+),\s*(\S+)$", asm)
    if m2:
        return f"{prefix}csrrw   zero, {m2.group(1)}, {m2.group(2)}"
    
    m2 = re.match(r"^snez\s+(\S+),\s*(\S+)$", asm)
    if m2:
        return f"{prefix}sltu    {m2.group(1)}, zero, {m2.group(2)}"

    return s

# -------------------------------------------------------------
# 3) RUN RISCV-DV GENERATOR
# -------------------------------------------------------------
cmd = ["python3", "run.py", "--test", TEST_NAME, "--isa", ISA, "--simulator", SIMULATOR]
print("\n" + "="*50)
print("Running riscv-dv generator:", " ".join(cmd))
print("="*50)
subprocess.run(cmd, cwd=str(RISCV_DV_ROOT), check=True)

out_dirs = sorted(RISCV_DV_ROOT.glob("out_*"), key=lambda p: p.stat().st_mtime, reverse=True)
if not out_dirs:
    raise RuntimeError(f"No out_* folder found in {RISCV_DV_ROOT}")

riscv_dv_out = out_dirs[0]
print(f"\nUsing newest output folder:\n  {riscv_dv_out}\n")

asm_dir   = riscv_dv_out / "asm_test"
spike_dir = riscv_dv_out / "spike_sim"

if not asm_dir.exists():
    raise RuntimeError(f"asm_test folder not found: {asm_dir}")
if not spike_dir.exists():
    raise RuntimeError(f"spike_sim folder not found: {spike_dir}")

# -------------------------------------------------------------
# 4) COMPILE VERILOG ONCE IN QUESTA
# -------------------------------------------------------------
print("Preparing Questa compilation...")
os.chdir(verilog_dir)

if os.path.exists("work"):
    shutil.rmtree("work")
    print("Cleaned existing 'work' directory.")

verilog_files = [f for f in os.listdir(verilog_dir) if f.endswith(".v")]
if not verilog_files:
    raise RuntimeError(f"No .v files found in {verilog_dir}")

for vf in verilog_files:
    subprocess.run(f"vlog +define+SIMULATION {vf}", shell=True, check=True)

tb_name = None
for vf in verilog_files:
    if "testbench" in vf.lower():
        with open(verilog_dir / vf) as f:
            for line in f:
                if line.strip().startswith("module "):
                    tb_name = line.split()[1].split("(")[0]
                    break
    if tb_name:
        break

if not tb_name:
    raise RuntimeError("Could not detect testbench top module.")

print(f"Detected testbench top: {tb_name}")

do_file = verilog_dir / "temp_wave.do"
with open(do_file, "w") as f:
    f.write("run 140us\nquit -f\n")

# -------------------------------------------------------------
# 5) PROCESS ALL GENERATED TESTS
# -------------------------------------------------------------
tests = sorted([p for p in asm_dir.iterdir() if p.suffix == ".bin"])
if not tests:
    raise RuntimeError(f"No .bin files found in {asm_dir}")

print("\n" + "="*50)
print(f"Processing {len(tests)} tests from riscv-dv")
print("="*50)

for idx, bin_path in enumerate(tests, start=1):
    base_name = bin_path.stem
    print(f"\n===== Test #{idx}: {base_name} =====")

    PROGRAM_BASE_ADDR = 0x80000000

    spike_log      = spike_dir / f"{base_name}.log"
    questa_log     = other_dir / f"{base_name}_questa.log"
    compare_out    = compare_dir / f"{base_name}_compare.txt"
    spike_norm_log = other_dir / f"{base_name}_spike_noalias.log"
    proc_norm_log  = other_dir / f"{base_name}_proc_noalias.log"

    if processor_log.exists():
        processor_log.unlink()

    print("Reading boot stub from Spike log...")
    boot_stub = []
    seen_pcs = set()

    if spike_log.exists():
        with open(spike_log, "r") as slog:
            for line in slog:
                line = line.strip()
                if not line.startswith("core") or ">>>>" in line:
                    continue

                parts = line.split()
                if len(parts) < 4:
                    continue

                pc_token     = parts[2]
                opcode_token = parts[3]

                if not pc_token.startswith("0x") or not opcode_token.startswith("("):
                    continue

                pc_val = int(pc_token, 16)
                if pc_val in seen_pcs:
                    continue
                seen_pcs.add(pc_val)

                op = opcode_token.strip("()")
                if op.lower().startswith("0x"):
                    op = op[2:]
                op = op.upper().zfill(8)

                boot_stub.append(op)
                if len(boot_stub) >= 5:
                    break

    print("Boot stub opcodes:", boot_stub)

    print("Writing memory.dat (instruction memory)...")
    with open(memory_dat, "w") as fmem:
        if boot_stub:
            fmem.write(f"@{BOOT_BASE_ADDR:08X}\n")
            for hexword in boot_stub:
                val = int(hexword, 16)
                b = val.to_bytes(4, byteorder="little")
                fmem.write(" ".join(f"{byte:02X}" for byte in b) + "\n")

        fmem.write("@00004000\n")
        with open(bin_path, "rb") as fbin:
            while True:
                word = fbin.read(4)
                if not word:
                    break
                if len(word) < 4:
                    word = word.ljust(4, b"\x00")
                fmem.write(" ".join(f"{byte:02X}" for byte in word) + "\n")

    print(f"memory.dat generated → {memory_dat}")

    print("Writing data.dat (data memory pointer)...")
    with open(data_dat, "w") as fdata:
        ptr_bytes = PROGRAM_BASE_ADDR.to_bytes(4, byteorder="little")
        fdata.write("@00001018\n")
        fdata.write(" ".join(f"{byte:02X}" for byte in ptr_bytes) + "\n")
    print(f"data.dat generated → {data_dat}")

    with open(pc_file, "w") as fpc:
        fpc.write(f"{BOOT_BASE_ADDR:08X}\n")
    print(f"pc.txt generated → {pc_file}")

    last_spike_pc = "FFFFFFFF"
    if spike_log.exists():
        with open(spike_log, "r") as slog:
            spike_pcs = [
                line.split()[2]
                for line in slog
                if line.strip().startswith("core")
                and len(line.split()) >= 4
                and line.split()[2].startswith("0x")
            ]
            if spike_pcs:
                last_spike_pc = spike_pcs[-1]

    with open(end_pc_file, "w") as fepc:
        fepc.write(f"{last_spike_pc[2:] if last_spike_pc.startswith('0x') else last_spike_pc}\n")
    print(f"end_pc.txt generated ({last_spike_pc}) → {end_pc_file}")

    print("Running Questa simulation...")
    with open(questa_log, "w") as qlog:
        subprocess.run(
            f'vsim -c -voptargs="+acc" {tb_name} -do temp_wave.do',
            shell=True,
            stdout=qlog,
            stderr=qlog
        )
    print("Questa log saved →", questa_log)

    print("Comparing Spike and Processor logs...")

    if not spike_log.exists():
        print(f"WARNING: Spike log not found: {spike_log}")
        continue

    s_lines = []
    with open(spike_log, "r") as fin, open(spike_norm_log, "w") as fout:
        for line in fin:
            norm = normalize_aliases(line)
            if norm is not None:
                fout.write(norm + "\n")
                s_lines.append(norm)

    p_lines = []
    if processor_log.exists():
        with open(processor_log, "r") as fin, open(proc_norm_log, "w") as fout:
            for line in fin:
                norm = normalize_aliases(line)
                if norm is not None:
                    fout.write(norm + "\n")
                    p_lines.append(norm)

        if len(p_lines) > len(s_lines):
            p_lines = p_lines[:len(s_lines)]

        diffs = []
        max_len = len(s_lines)

        for i in range(max_len):
            s_raw = s_lines[i].rstrip() if i < len(s_lines) else "<none>"
            p_raw = p_lines[i].rstrip() if i < len(p_lines) else "<none>"

            s_clean = re.sub(r'\s+', ' ', s_raw).strip()
            p_clean = re.sub(r'\s+', ' ', p_raw).strip()

            if s_clean != p_clean:
                diffs.append(
                    f"DIFF LINE {i+1}:\n"
                    f"  SPIKE: {s_raw}\n"
                    f"  PROC : {p_raw}\n\n"
                )

        with open(compare_out, "w") as fc:
            if diffs:
                fc.write("".join(diffs))
                print(f"{len(diffs)} differences found -> {compare_out}")
            else:
                fc.write("Logs match — GOOD!\n")
                print("Logs match — GOOD!")
    else:
        print(f"Processor log ({processor_log}) was not generated! Check Questa log for details.")

print("\n" + "="*50)
print("ALL RISCV-DV TESTS PROCESSED SUCCESSFULLY")
print("="*50 + "\n")