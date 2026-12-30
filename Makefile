# SPDX-License-Identifier: GPL-3.0-only
# Castlevania Chronicles for the Wii.  Run:  sh setup.sh "/path/to/the disc.bin"  once, then  make
# Needs devkitPPC (DEVKITPPC, DEVKITPRO) with libogc and libfat; the output is build/boot.dol
ifeq ($(strip $(DEVKITPPC)),)
$(error DEVKITPPC is not set)
endif
GEN     := work/gen
GENSRC  := $(wildcard $(GEN)/*.cpp)
ifeq ($(strip $(GENSRC)),)
$(error The game is not here yet: run  sh setup.sh "/path/to/the disc.bin"  first)
endif
OUT     := build
CXX     := $(DEVKITPPC)/bin/powerpc-eabi-g++
ELF2DOL := $(DEVKITPRO)/tools/bin/elf2dol
MACHDEP := -DGEKKO -mrvl -mcpu=750 -meabi -mhard-float
INC     := -Iruntime -Imachine -Iwii -I$(DEVKITPRO)/libogc/include -I$(DEVKITPRO)/portlibs/ppc/include
OPT     ?= -O3
LTO     ?= 1
TUNE    := -fno-math-errno -fno-trapping-math -fno-stack-protector -DNDEBUG -ffunction-sections -fdata-sections
ifeq ($(LTO),1)
TUNE    += -flto=auto -fuse-linker-plugin
endif
COMMON  := -g -fsigned-char -w $(MACHDEP) $(TUNE) $(INC) -fno-strict-aliasing -ffp-contract=off
CXXFLAGS := -std=gnu++20 $(COMMON)
LDFLAGS := -g $(MACHDEP) $(TUNE) $(OPT) -Wl,--gc-sections -L$(DEVKITPRO)/libogc/lib/wii -L$(DEVKITPRO)/portlibs/ppc/lib
LIBS    := -lfat -lwiiuse -lbte -logc -lm

SRC     := $(wildcard machine/*.cpp) wii/main_psx.cpp wii/gx_psx.cpp wii/mem2.cpp
OBJS    := $(patsubst $(GEN)/%.cpp,$(OUT)/gen/%.o,$(GENSRC)) $(patsubst %.cpp,$(OUT)/%.o,$(SRC))
# The translated program is made small: the processor's cache is
GENOPT  := -Os

all: $(OUT)/boot.dol
$(OUT)/gen/%.o: $(GEN)/%.cpp
	@mkdir -p $(dir $@) && echo CXX $(notdir $<) && $(CXX) $(GENOPT) $(CXXFLAGS) -I$(GEN) -MMD -c $< -o $@
$(OUT)/%.o: %.cpp
	@mkdir -p $(dir $@) && echo CXX $(notdir $<) && $(CXX) $(OPT) $(CXXFLAGS) -MMD -c $< -o $@
$(OUT)/cvchron.elf: $(OBJS)
	@echo LINK && $(CXX) $(LDFLAGS) $(OBJS) $(LIBS) -o $@
$(OUT)/boot.dol: $(OUT)/cvchron.elf
	@$(ELF2DOL) $< $@ && ls -l $@
clean:
	rm -rf $(OUT)
.PHONY: all clean
-include $(shell find $(OUT) -name '*.d' 2>/dev/null)
