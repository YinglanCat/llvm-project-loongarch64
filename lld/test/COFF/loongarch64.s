# REQUIRES: loongarch
# RUN: split-file %s %t.dir
# RUN: llvm-dlltool -m loongarch64 -d %t.dir/lib.def -l %t.lib
# RUN: llvm-mc -triple=loongarch64-w64-windows-gnu -filetype=obj %t.dir/main.s -o %t.obj
# RUN: lld-link -machine:loongarch64 -entry:entry -subsystem:console -out:%t.exe %t.obj %t.lib
# RUN: llvm-readobj --file-headers --coff-imports --coff-basereloc %t.exe | FileCheck %s
# RUN: llvm-objdump -d --no-show-raw-insn --no-print-imm-hex %t.exe | FileCheck %s --check-prefix=DIS
# RUN: llvm-objdump -s -j .data %t.exe | FileCheck %s --check-prefix=DATA

# CHECK: Machine: IMAGE_FILE_MACHINE_LOONGARCH64 (0x6264)
# CHECK: Magic: 0x20B
# CHECK: AddressOfEntryPoint: 0x1000
# CHECK: ImageBase: 0x140000000
# CHECK: Name: LATEST.dll
# CHECK: ImportAddressTableRVA: 0x2038
# CHECK: Symbol: LaExportedFunction (0)
# CHECK: Type: DIR64
# CHECK-NEXT: Address: 0x3000
# CHECK: Type: DIR64
# CHECK-NEXT: Address: 0x3016

# DIS:      140001000: beq $a0, $a1, 36
# DIS-NEXT: 140001004: bnez $a0, 32
# DIS-NEXT: 140001008: bl 28
# DIS-NEXT: 14000100c: pcalau12i $a0, 3
# DIS-NEXT: 140001010: addi.d $a0, $a0, -2019
# DIS-NEXT: 140001014: pcaddu18i $ra, 0
# DIS-NEXT: 140001018: jirl $ra, $ra, 16
# DIS-NEXT: 14000101c: bl 12
# DIS-NEXT: 140001020: ret
# DIS-NEXT: 140001024: ret
# DIS-NEXT: 140001028: pcalau12i $t0, 1
# DIS-NEXT: 14000102c: ld.d $t0, $t0, 56
# DIS-NEXT: 140001030: jr $t0

# DATA:      140003000 2c100040 01000000 28100000 01002c00
# DATA-NEXT: 140003010 000012e0 ffff0010 00400100 0000

#--- lib.def
LIBRARY LATEST.dll
EXPORTS
  LaExportedFunction

#--- main.s
.text
.globl entry
entry:
  beq $a0, $a1, out
  bnez $a0, out
  bl out
  la.pcrel $a0, .Ldata+0x807
  pcaddu18i $ra, %call36(out)
  jirl $ra, $ra, 0
  bl LaExportedFunction
  ret
.section .text$callee,"xr"
.globl out
out:
  ret
.data
.dword out+8
.rva out+4
.secidx out
.secrel32 out+8
.word out-.
.Ldata:
.dword entry
