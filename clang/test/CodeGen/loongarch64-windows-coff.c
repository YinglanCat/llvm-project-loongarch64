// REQUIRES: loongarch-registered-target
// RUN: %clang -target loongarch64-w64-mingw32 -ffreestanding -O2 -c %s -o %t.obj
// RUN: llvm-readobj --file-headers -r %t.obj | FileCheck %s
// RUN: %clang -target loongarch64-pc-windows-msvc -ffreestanding -O2 -S %s -o %t.s
// RUN: llvm-mc -triple=loongarch64-pc-windows-msvc -filetype=obj %t.s -o %t.rt.obj
// RUN: llvm-nm -g -P %t.obj > %t.syms
// RUN: llvm-nm -g -P %t.rt.obj | diff -u %t.syms -

// RUN: %clang -target loongarch64-w64-mingw32-elf -ffreestanding -Werror -fsyntax-only %s
int __stdcall stdcall_func(int);
int __thiscall thiscall_func(void *);
int __fastcall fastcall_func(int);

#if !defined(_WIN32) || !defined(_WIN64) || !defined(_M_LOONGARCH64) || \
    defined(__loongarch_lp64) || defined(__LP64__)
#error Incorrect LoongArch Windows data model
#endif
_Static_assert(sizeof(long) == 4 && sizeof(void *) == 8, "LLP64");
_Static_assert(sizeof(__WCHAR_TYPE__) == 2 && sizeof(long double) == 8, "Windows types");
_Static_assert(sizeof(__SIZE_TYPE__) == 8 && sizeof(__INTPTR_TYPE__) == 8, "pointer types");

__declspec(dllimport) extern int imported;
extern int callee(int);
extern char data[];
int caller(void) { return callee(imported) + 1; }
char *large(void) { return data + 0x100000; }
void *ptr = &caller;

// CHECK: Machine: IMAGE_FILE_MACHINE_LOONGARCH64 (0x6264)
// CHECK: IMAGE_REL_LOONGARCH_PCALA_HI20 __imp_imported
// CHECK: IMAGE_REL_LOONGARCH_PCALA_LO12 __imp_imported
// CHECK: IMAGE_REL_LOONGARCH_{{CALL36|B26}} callee
// CHECK: IMAGE_REL_LOONGARCH_PCALA_HI20 data
// CHECK: IMAGE_REL_LOONGARCH_PCALA_LO12 data
// CHECK: IMAGE_REL_LOONGARCH_ADDR64 caller

// RUN: %clang -target loongarch64-w64-mingw32 -ffreestanding -gdwarf-2 -c %s -o %t.dbg.obj
// RUN: llvm-dwarfdump --verify %t.dbg.obj 2>&1 | FileCheck %s --check-prefix=DWARF
// DWARF-NOT: failed to compute relocation
// DWARF: No errors.
