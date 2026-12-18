#
# PC unit tests for BM2600Pad (Stella Atari 2600 core + GPIO joystick/paddle input + OSD).
#

ROOT := ../..
STELLA_DIR := $(ROOT)/third_party/stella
include $(ROOT)/src/a2600/stella.mk

CC  ?= cc
CXX ?= c++

STELLA_INCLUDES := \
	-I$(STELLA_DIR)/compat \
	-I$(STELLA_DIR)/stubs \
	-I$(STELLA_DIR)/src \
	-I$(STELLA_DIR)/src/emucore \
	-I$(STELLA_DIR)/src/common \
	-I$(STELLA_DIR)/src/gui

COMMON_DEFS := \
	-DBM2600PAD_VERSION=\"1.0.0\" \
	-DBM2600PAD_GIT=\"test\" \
	-D__LIBRETRO__ \
	-DTHUMB_SUPPORT

CFLAGS   := -O2 -w $(COMMON_DEFS) $(STELLA_INCLUDES)
CXXFLAGS := -std=gnu++14 -O2 -w -fno-strict-overflow $(COMMON_DEFS) $(STELLA_INCLUDES)
TEST_CXXFLAGS := -std=gnu++14 -Wall -Wextra -Wno-unused-parameter -O2 \
                 $(COMMON_DEFS) -I$(ROOT)/src -I$(ROOT)/src/a2600 $(STELLA_INCLUDES)

OBJDIR := obj
STELLA_C_OBJS   := $(addprefix $(OBJDIR)/st/,$(STELLA_C_SRCS:.c=.o))
STELLA_CXX_OBJS := $(addprefix $(OBJDIR)/st/,$(STELLA_CXX_SRCS:.cxx=.o))

APP_OBJS := \
	$(OBJDIR)/bm2600pad_test.o \
	$(OBJDIR)/input.o \
	$(OBJDIR)/osd.o

all: bm2600pad_test

$(OBJDIR)/st/%.o: $(STELLA_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c -o $@ $<

$(OBJDIR)/st/%.o: $(STELLA_DIR)/%.cxx
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -c -o $@ $<

$(OBJDIR)/bm2600pad_test.o: bm2600pad_test.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(TEST_CXXFLAGS) -c -o $@ $<

$(OBJDIR)/input.o: $(ROOT)/src/a2600/input.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(TEST_CXXFLAGS) -c -o $@ $<

$(OBJDIR)/osd.o: $(ROOT)/src/a2600/osd.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(TEST_CXXFLAGS) -c -o $@ $<

bm2600pad_test: $(APP_OBJS) $(STELLA_C_OBJS) $(STELLA_CXX_OBJS)
	$(CXX) -o $@ $(APP_OBJS) $(STELLA_C_OBJS) $(STELLA_CXX_OBJS) -lm

test: bm2600pad_test
	./bm2600pad_test

clean:
	rm -rf $(OBJDIR) bm2600pad_test

.PHONY: all test clean
