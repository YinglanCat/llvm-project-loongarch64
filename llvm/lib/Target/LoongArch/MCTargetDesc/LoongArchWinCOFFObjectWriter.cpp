//===-- LoongArchWinCOFFObjectWriter.cpp - LoongArch COFF writer ---------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "LoongArchFixupKinds.h"
#include "LoongArchMCTargetDesc.h"
#include "llvm/BinaryFormat/COFF.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCValue.h"
#include "llvm/MC/MCWinCOFFObjectWriter.h"

using namespace llvm;

namespace {
class LoongArchWinCOFFObjectWriter final : public MCWinCOFFObjectTargetWriter {
public:
  LoongArchWinCOFFObjectWriter()
      : MCWinCOFFObjectTargetWriter(COFF::IMAGE_FILE_MACHINE_LOONGARCH64) {}

  unsigned getRelocType(MCContext &Ctx, const MCValue &Target,
                        const MCFixup &Fixup, bool IsCrossSection,
                        const MCAsmBackend &MAB) const override;
};
} // namespace

unsigned LoongArchWinCOFFObjectWriter::getRelocType(
    MCContext &Ctx, const MCValue &Target, const MCFixup &Fixup,
    bool IsCrossSection, const MCAsmBackend &) const {
  if (IsCrossSection || Fixup.isPCRel()) {
    if (Fixup.getKind() == FK_Data_4 && !Target.getSpecifier())
      return COFF::IMAGE_REL_LOONGARCH_REL32;
    if (IsCrossSection) {
      Ctx.reportError(Fixup.getLoc(),
                      "cannot represent this difference in COFF");
      return COFF::IMAGE_REL_LOONGARCH_ABSOLUTE;
    }
  }
  switch (Fixup.getKind()) {
  case FK_Data_4:
    if (Target.getSpecifier() == MCSymbolRefExpr::VK_COFF_IMGREL32)
      return COFF::IMAGE_REL_LOONGARCH_ADDR32NB;
    if (!Target.getSpecifier())
      return COFF::IMAGE_REL_LOONGARCH_ADDR32;
    break;
  case FK_Data_8:
    if (!Target.getSpecifier() && !Fixup.isPCRel())
      return COFF::IMAGE_REL_LOONGARCH_ADDR64;
    break;
  case FK_SecRel_2:
    return COFF::IMAGE_REL_LOONGARCH_SECTION;
  case FK_SecRel_4:
    return COFF::IMAGE_REL_LOONGARCH_SECREL;
  case LoongArch::fixup_loongarch_b16:
    return COFF::IMAGE_REL_LOONGARCH_B16;
  case LoongArch::fixup_loongarch_b21:
    return COFF::IMAGE_REL_LOONGARCH_B21;
  case LoongArch::fixup_loongarch_b26:
    return COFF::IMAGE_REL_LOONGARCH_B26;
  case ELF::R_LARCH_PCALA_HI20:
    return COFF::IMAGE_REL_LOONGARCH_PCALA_HI20;
  case ELF::R_LARCH_PCALA_LO12:
    return COFF::IMAGE_REL_LOONGARCH_PCALA_LO12;
  case ELF::R_LARCH_CALL36:
    return COFF::IMAGE_REL_LOONGARCH_CALL36;
  }
  Ctx.reportError(Fixup.getLoc(), "unsupported LoongArch COFF relocation");
  return COFF::IMAGE_REL_LOONGARCH_ABSOLUTE;
}

std::unique_ptr<MCObjectTargetWriter>
llvm::createLoongArchWinCOFFObjectWriter() {
  return std::make_unique<LoongArchWinCOFFObjectWriter>();
}
