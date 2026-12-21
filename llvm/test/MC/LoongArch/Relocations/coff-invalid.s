# RUN: not llvm-mc -triple=loongarch64-w64-windows-gnu -filetype=obj %s -o /dev/null 2>&1 | FileCheck %s

.byte ext
# CHECK: error: unsupported LoongArch COFF relocation
.quad ext-.
# CHECK: error: cannot represent this difference in COFF
la.pcrel $a0, ext+524288
# CHECK: error: fixup value out of range [-524288, 524287]
la.got $a0, ext
# CHECK: error: unsupported LoongArch COFF relocation
.data
base:
.section .rdata,"dr"
.word ext-base
# CHECK: error: COFF subtraction requires a symbol in the current section
