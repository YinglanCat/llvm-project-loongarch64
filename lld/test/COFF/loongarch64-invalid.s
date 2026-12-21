# REQUIRES: loongarch
# RUN: llvm-mc -triple=loongarch64-w64-mingw32 -filetype=obj %s -o %t.obj
# RUN: not lld-link -entry:entry -subsystem:console -out:%t.exe %t.obj 2>&1 | FileCheck %s

# CHECK-DAG: error: LoongArch ADDR32 relocation out of range
# CHECK-DAG: error: LoongArch B16 target out of range or misaligned
# CHECK-DAG: error: LoongArch CALL36 requires a pcaddu18i/jirl pair
# CHECK-DAG: error: LoongArch relocation extends beyond section

.text
.globl entry
entry:
  beq $a0, $a1, far
  pcaddu18i $ra, %call36(far)
  jirl $ra, $t0, 0
  pcaddu18i $ra, %call36(far)
.section .text$callee,"xr"
.space 0x20000
far:
  ret
.data
.word entry
