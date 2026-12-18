#
# Builds the PC tests for the Pi 5 direct display driver (src/kms/pi5/, test_pi5.cpp).
#
#   tools/pi4kms/run_tests.sh
#

ROOT := ../..
CXX ?= c++
CXXFLAGS = -O2 -g -Wall -Wextra -std=c++17

OUT := build

all: $(OUT)/pi5kms_test

$(OUT)/pi5kms_test: test_pi5.cpp $(ROOT)/src/kms/pi5/dlist.cpp $(ROOT)/src/kms/pi5/phy.cpp \
                   $(wildcard $(ROOT)/src/kms/pi5/*.h)
	@mkdir -p $(OUT)
	$(CXX) $(CXXFLAGS) -o $@ test_pi5.cpp $(ROOT)/src/kms/pi5/dlist.cpp $(ROOT)/src/kms/pi5/phy.cpp

clean:
	rm -rf $(OUT)
