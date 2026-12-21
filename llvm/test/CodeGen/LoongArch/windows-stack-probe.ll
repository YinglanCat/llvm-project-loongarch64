; RUN: llc -mtriple=loongarch64-w64-windows-gnu-elf < %s | FileCheck %s --check-prefix=WIN
; RUN: llc -mtriple=loongarch64-pc-windows-msvc < %s | FileCheck %s --check-prefix=WIN
; RUN: llc -mtriple=loongarch64-unknown-linux-gnu < %s | FileCheck %s --check-prefix=ELF

declare void @use(ptr)

define void @large_frame() nounwind {
; WIN-LABEL: large_frame:
; WIN-COUNT-3: st.d $zero, $sp, 0
; WIN: ret
; ELF-LABEL: large_frame:
; ELF-NOT: st.d $zero, $sp, 0
; ELF: ret
  %buffer = alloca [16640 x i8], align 16
  call void @use(ptr %buffer)
  ret void
}
