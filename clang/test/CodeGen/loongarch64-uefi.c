// REQUIRES: loongarch-registered-target
// RUN: %clang -target loongarch64-unknown-uefi -ffreestanding -O2 -c %s -o %t.obj
// RUN: llvm-readobj --file-headers %t.obj | FileCheck %s
// RUN: %clang -target loongarch64-unknown-uefi -mlsx -dM -E %s | FileCheck %s --check-prefix=LSX

#if !defined(__UEFI__) || defined(__loongarch_lp64) || defined(__LP64__)
#error Incorrect UEFI target
#endif
_Static_assert(sizeof(long) == 4 && sizeof(void *) == 8, "LLP64");
_Static_assert(sizeof(__WCHAR_TYPE__) == 2, "UEFI CHAR16");
#ifdef __loongarch_sx
_Static_assert(0, "Firmware entry requires scalar code by default");
#endif
unsigned long long EfiMain(void *image, void *system_table) { return 0; }

// CHECK: Machine: IMAGE_FILE_MACHINE_LOONGARCH64 (0x6264)
// LSX: #define __loongarch_sx 1
