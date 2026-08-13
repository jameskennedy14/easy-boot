[BITS 16]
[ORG 0x7C00]

KERNEL_LOAD_ADDRESS equ 0x1000
BOOTLOADER_STACK_POINTER equ 0x7C00
PROTECTED_MODE_STACK_BASE equ 0x90000

BIOS_READ_SECTOR_FUNCTION equ 0x02
SECTORS_TO_READ equ 15
FIRST_CYLINDER equ 0
KERNEL_START_SECTOR equ 2
FIRST_HEAD equ 0

bootloader_entry:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, BOOTLOADER_STACK_POINTER
    mov [biosBootDriveNum], dl
    call loadKernelFromDisk
    call protectedMode
    jmp $

loadKernelFromDisk:
    mov ah, BIOS_READ_SECTOR_FUNCTION
    mov al, SECTORS_TO_READ
    mov ch, FIRST_CYLINDER
    mov cl, KERNEL_START_SECTOR
    mov dh, FIRST_HEAD
    mov dl, [biosBootDriveNum]
    mov bx, KERNEL_LOAD_ADDRESS
    int 0x13
    jc $
    ret

protectedMode:
    cli
    lgdt [tablePointer]
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp segSelect:initProtectedMode

[BITS 32]

initProtectedMode:
    mov ax, dataSegSelect
    mov ds, ax
    mov ss, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ebp, PROTECTED_MODE_STACK_BASE
    mov esp, ebp
    call KERNEL_LOAD_ADDRESS
    jmp $

tableStart:
    dq 0x0

segDescript:
    dw 0xFFFF
    dw 0x0
    db 0x0
    db 10011010b
    db 11001111b
    db 0x0

dataSegDescript:
    dw 0xFFFF
    dw 0x0
    db 0x0
    db 10010010b
    db 11001111b
    db 0x0

descriptTableEnd:

tablePointer:
    dw descriptTableEnd - tableStart - 1
    dd tableStart

segSelect equ segDescript - tableStart
dataSegSelect equ dataSegDescript - tableStart

biosBootDriveNum db 0

times 510-($-$$) db 0
dw 0xAA55