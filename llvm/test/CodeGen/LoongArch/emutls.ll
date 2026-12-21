; RUN: not llc --mtriple=loongarch64 -emulated-tls -mattr=+d \
; RUN:     -relocation-model=pic < %s 2>&1 | FileCheck %s

; RUN: llc -mtriple=loongarch64-w64-windows-gnu-elf -emulated-tls -mattr=+d < %s | FileCheck %s --check-prefix=WIN
; WIN-LABEL: get_x:
; WIN: __emutls_v.x
; WIN: __emutls_get_address
; WIN: __emutls_t.x

; CHECK: LLVM ERROR: the emulated TLS is prohibited

@x = thread_local global i8 7, align 2

define ptr @get_x() nounwind {
entry:
  ret ptr @x
}
