CC      = riscv64-unknown-elf-gcc
OBJCOPY = riscv64-unknown-elf-objcopy
GDB     = gdb-multiarch
QEMU    = qemu-system-riscv32

# RV32IMAC target flags
CFLAGS  = -march=rv32imac_zicsr_zifencei -mabi=ilp32 -mcmodel=medany -ffreestanding -nostdlib -O0 -g -Wall
LDFLAGS = -T link.ld -nostdlib -lgcc

BUILD_DIR = build
SRCS_C    = main.c
SRCS_S    = boot.S
OBJS      = $(BUILD_DIR)/boot.o $(BUILD_DIR)/main.o $(BUILD_DIR)/uart.o
TARGET    = $(BUILD_DIR)/rtos.elf
FLASH_BIN = $(BUILD_DIR)/rtos.bin
QEMU_IMG  = $(BUILD_DIR)/qemu-flash.img

.PHONY: all clean compdb qemu qemu-gdb gdb

all: $(TARGET) $(FLASH_BIN) $(QEMU_IMG)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/%.o: %.S | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(TARGET): $(OBJS) link.ld
	$(CC) $(CFLAGS) $(OBJS) $(LDFLAGS) -o $@

# Raw flash contents (extracts all loadable flash LMA sections, including .text.entry and .data)
$(FLASH_BIN): $(TARGET)
	$(OBJCOPY) -O binary $< $@

# QEMU pflash device needs an image of exactly 32 MB
$(QEMU_IMG): $(FLASH_BIN)
	cp $< $@
	truncate -s 32M $@

clean:
	rm -rf $(BUILD_DIR)

# Generate compile_commands.json for clangd
compdb:
	bear -- $(MAKE) -B all

# Run QEMU directly (press Ctrl+A then X to exit)
qemu: $(QEMU_IMG)
	$(QEMU) -M virt -cpu rv32 -nographic -bios none -drive if=pflash,format=raw,unit=0,file=$(QEMU_IMG)

# Run QEMU frozen, waiting for GDB on IPv4 127.0.0.1:1234
qemu-gdb: $(QEMU_IMG)
	$(QEMU) -M virt -cpu rv32 -nographic -bios none -drive if=pflash,format=raw,unit=0,file=$(QEMU_IMG) -gdb tcp:127.0.0.1:1234 -S

# Connect GDB in another shell
gdb: $(TARGET)
	$(GDB) $(TARGET) \
	  -ex "set pagination off" \
	  -ex "set remotetimeout 10" \
	  -ex "set architecture riscv:rv32" \
	  -ex "target remote 127.0.0.1:1234" \
	  -ex "b _start" \
	  -ex "b kmain"