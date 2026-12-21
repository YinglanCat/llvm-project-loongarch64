; RUN: llc -mtriple=loongarch64-w64-windows-gnu-elf -mattr=+relax -filetype=obj %s -o %t
; RUN: llvm-readobj -r %t | FileCheck %s

; CHECK: R_LARCH_PCALA_HI20 __imp_ObjectType
; CHECK-NOT: R_LARCH_RELAX
; CHECK: R_LARCH_PCALA_LO12 __imp_ObjectType
; CHECK-NOT: R_LARCH_RELAX
; CHECK: R_LARCH_GOT_PC_HI20 LocalDeclaration
; CHECK: R_LARCH_GOT_PC_LO12 LocalDeclaration
; CHECK: R_LARCH_RELAX
; CHECK: R_LARCH_PCALA_HI20 __imp_CopyWrite
; CHECK-NOT: R_LARCH_RELAX
; CHECK: R_LARCH_PCALA_LO12 __imp_CopyWrite
; CHECK-NOT: R_LARCH_RELAX

@ObjectType = external dllimport global ptr
@LocalDeclaration = external global ptr

define ptr @imported() {
  %p = load ptr, ptr @ObjectType
  ret ptr %p
}

define ptr @ordinary() {
  %p = load ptr, ptr @LocalDeclaration
  ret ptr %p
}

declare dllimport void @CopyWrite()

define ptr @callback() {
  ret ptr @CopyWrite
}
