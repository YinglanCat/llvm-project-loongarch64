; RUN: llc -mtriple=loongarch64-w64-windows-gnu -filetype=obj %s -o %t.gnu.obj
; RUN: llvm-nm -P %t.gnu.obj | FileCheck %s --check-prefix=GNU
; RUN: llc -mtriple=loongarch64-pc-windows-msvc -filetype=obj %s -o %t.msvc.obj
; RUN: llvm-nm -P %t.msvc.obj | FileCheck %s --check-prefix=MSVC

; GNU-NOT: __real@
; GNU: mul T
; MSVC: __real@40091eb851eb851f R
; MSVC: mul T

define double @mul(double %x) {
  %y = fmul double %x, 0x40091EB851EB851F
  ret double %y
}
