volatile unsigned short* vga_text_buffer = (unsigned short*)0xB8000;

extern "C" void kernel_main(){
    const int total_screen_cells = 2000;
    const unsigned short white_on_black = 0x0F00;
    const unsigned short green_on_black = 0x0A00;
    
    for(int cell_index = 0; cell_index < total_screen_cells; cell_index++){
        vga_text_buffer[cell_index] = white_on_black | ' ';
    }

    const char* boot_message = "booted up";
    
    for(int char_index = 0; *boot_message; char_index++){
        vga_text_buffer[char_index] = green_on_black | *boot_message++;
    }

    for(;;){
        asm("hlt");
    }
}