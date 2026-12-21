# RUN: llvm-mc -triple=loongarch64-pc-windows-msvc -filetype=obj %s -o %t.obj
# RUN: llvm-readobj --file-headers -r %t.obj | FileCheck %s
# RUN: llvm-mc -triple=loongarch64-w64-mingw32 %s | llvm-mc -triple=loongarch64-w64-mingw32 -filetype=obj -o %t.rt.obj
# RUN: llvm-nm -P %t.obj > %t.syms
# RUN: llvm-nm -P %t.rt.obj | diff -u %t.syms -
# RUN: llvm-objdump -dr %t.obj | sed '1,2d' > %t.dis
# RUN: llvm-objdump -dr %t.rt.obj | sed '1,2d' | diff -u %t.dis -

# CHECK: Machine: IMAGE_FILE_MACHINE_LOONGARCH64 (0x6264)
# CHECK: Section (1) .text {
# CHECK-NEXT: 0x0 IMAGE_REL_LOONGARCH_B16 out
# CHECK-NEXT: 0x4 IMAGE_REL_LOONGARCH_B21 out
# CHECK-NEXT: 0x8 IMAGE_REL_LOONGARCH_B26 out
# CHECK-NEXT: 0xC IMAGE_REL_LOONGARCH_PCALA_HI20 .Ldata
# CHECK-NEXT: 0x10 IMAGE_REL_LOONGARCH_PCALA_LO12 .Ldata
# CHECK-NEXT: 0x14 IMAGE_REL_LOONGARCH_CALL36 out
# CHECK-NEXT: }
# CHECK-NEXT: Section (2) .data {
# CHECK-NEXT: 0x0 IMAGE_REL_LOONGARCH_ADDR32 out
# CHECK-NEXT: 0x4 IMAGE_REL_LOONGARCH_ADDR64 out
# CHECK-NEXT: 0xC IMAGE_REL_LOONGARCH_ADDR32NB out
# CHECK-NEXT: 0x10 IMAGE_REL_LOONGARCH_SECTION out
# CHECK-NEXT: 0x12 IMAGE_REL_LOONGARCH_SECREL out
# CHECK-NEXT: 0x16 IMAGE_REL_LOONGARCH_REL32 out
# CHECK-NEXT: 0x1A IMAGE_REL_LOONGARCH_ADDR64 f
# CHECK-NEXT: 0x22 IMAGE_REL_LOONGARCH_ADDR32NB out
# CHECK-NEXT: }

.text
.option relax
.globl f
f:
  beq $a0, $a1, out
  bnez $a0, out
  bl out
  la.pcrel $a0, .Ldata+0x807
  pcaddu18i $ra, %call36(out)
  jirl $ra, $ra, 0
  ret
.data
.word out
.dword out+8
.rva out+4
.secidx out
.secrel32 out+8
.word out-.
.Ldata:
.dword f
.long out@IMGREL
