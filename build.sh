#!/bin/bash
nasm -f bin bootloader.asm -o b.bin
i686-elf-g++ -m32 -ffreestanding -c kernel.cpp -o k.o
i686-elf-ld -Ttext 0x1000 --oformat binary k.o -o k.bin
cat b.bin k.bin > o.bin
qemu-system-x86_64 -drive format=raw,file=o.bin
