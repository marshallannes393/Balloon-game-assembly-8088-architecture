[org 0x0100]

start:
    mov ax, 0003h
    int 10h

    mov ax, 0600h
    mov bh, 3Fh
    xor cx, cx
    mov dx, 184Fh
    int 10h

    mov bl, 3Eh
    call draw_full_border

    mov ah, 02h
    mov bh, 0
    mov dh, 8
    mov dl, 32
    int 10h
    mov si, title_str
    mov bl, 3Fh
    call print_string_color

    mov ah, 02h
    mov dh, 10
    mov dl, 37
    int 10h
    mov si, start_art_1
    call print_string_color
    
    mov ah, 02h
    mov dh, 11
    mov dl, 37
    int 10h
    mov si, start_art_2
    call print_string_color

    mov ah, 02h
    mov dh, 12
    mov dl, 37
    int 10h
    mov si, start_art_3
    call print_string_color

    mov ah, 02h
    mov dh, 16
    mov dl, 27
    int 10h
    mov si, anykey_str
    mov bl, 30h
    call print_string_color

    xor ah, ah
    int 16h

init_game:
    mov word [current_score], 0
    mov byte [game_seconds], 60
    mov byte [tick_counter], 0
    mov word [music_idx], 0 
    
    mov byte [ballA_y], 21
    mov byte [ballB_y], 18
    mov byte [ballC_y], 21
    mov byte [ballD_y], 17

    mov byte [ballA_on], 1
    mov byte [ballB_on], 1
    mov byte [ballC_on], 1
    mov byte [ballD_on], 1

    xor ax, ax
    mov es, ax
    mov ax, [es:046Ch]
    mov [last_tick], ax

    mov ax, 0600h
    mov bh, 1Fh
    xor cx, cx
    mov dx, 184Fh
    int 10h

    mov bl, 6Eh
    call draw_full_border
    
    call draw_static_ui

game_loop:
    mov ah, 01h
    int 16h
    jz check_timer_logic

    mov ah, 00h
    int 16h
    call handle_input

check_timer_logic:
    xor ax, ax
    mov es, ax
    mov ax, [es:046Ch]
    sub ax, [last_tick]
    
    cmp ax, 9
    jl game_loop

    xor ax, ax
    mov es, ax
    mov ax, [es:046Ch]
    mov [last_tick], ax

  
    call update_bg_music


    call erase_balloons
    call move_balloons
    call draw_balloons
    
    mov bl, 6Eh
    call draw_full_border

    inc byte [tick_counter]
    cmp byte [tick_counter], 2
    jl skip_timer_dec

    mov byte [tick_counter], 0
    dec byte [game_seconds]
    cmp byte [game_seconds], 0
    jz goto_game_over

    call update_ui_values

skip_timer_dec:
    call update_ui_values
    jmp game_loop

goto_game_over:
    call stop_sound
    jmp game_over_seq

handle_input:
    cmp al, 'a'
    je pop_A
    cmp al, 'A'
    je pop_A
    
    cmp al, 'b'
    je pop_B
    cmp al, 'B'
    je pop_B

    cmp al, 'c'
    je pop_C
    cmp al, 'C'
    je pop_C

    cmp al, 'd'
    je pop_D
    cmp al, 'D'
    je pop_D
    ret

pop_A:
    cmp byte [ballA_on], 1
    jne ret_inp
    call erase_ball_A
    add word [current_score], 10
    call update_ui_values
    mov byte [ballA_y], 21
    call sound_burst
    ret

pop_B:
    cmp byte [ballB_on], 1
    jne ret_inp
    call erase_ball_B
    add word [current_score], 10
    call update_ui_values
    mov byte [ballB_y], 19
    call sound_burst
    ret

pop_C:
    cmp byte [ballC_on], 1
    jne ret_inp
    call erase_ball_C
    add word [current_score], 10
    call update_ui_values
    mov byte [ballC_y], 21
    call sound_burst
    ret

pop_D:
    cmp byte [ballD_on], 1
    jne ret_inp
    call erase_ball_D
    add word [current_score], 10
    call update_ui_values
    mov byte [ballD_y], 18
    call sound_burst
    ret

ret_inp:
    ret

move_balloons:
    cmp byte [ballA_on], 1
    jne m_b
    dec byte [ballA_y]
    cmp byte [ballA_y], 4
    jg m_b
    mov byte [ballA_y], 21
m_b:
    cmp byte [ballB_on], 1
    jne m_c
    dec byte [ballB_y]
    cmp byte [ballB_y], 4
    jg m_c
    mov byte [ballB_y], 19
m_c:
    cmp byte [ballC_on], 1
    jne m_d
    dec byte [ballC_y]
    cmp byte [ballC_y], 4
    jg m_d
    mov byte [ballC_y], 21
m_d:
    cmp byte [ballD_on], 1
    jne m_end
    dec byte [ballD_y]
    cmp byte [ballD_y], 4
    jg m_end
    mov byte [ballD_y], 18
m_end:
    ret

draw_static_ui:
    mov ah, 02h
    mov bh, 0
    mov dh, 1
    mov dl, 27
    int 10h
    mov si, header_str
    mov bl, 1Fh
    call print_string_color

    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 5
    int 10h
    mov si, score_label
    mov bl, 1Fh
    call print_string_color

    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 60
    int 10h
    mov si, time_label
    mov bl, 1Fh
    call print_string_color

    call update_ui_values
    ret

update_ui_values:
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 12
    int 10h
    mov ax, [current_score]
    call print_num

    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 68
    int 10h
    xor ax, ax
    mov al, [game_seconds]
    call print_num
    ret

draw_balloons:
    cmp byte [ballA_on], 1
    jne d_b
    mov dh, [ballA_y]
    mov dl, 10
    mov si, ballA_mid
    mov bl, 1Ch
    call draw_one_balloon
d_b:
    cmp byte [ballB_on], 1
    jne d_c
    mov dh, [ballB_y]
    mov dl, 35
    mov si, ballB_mid
    mov bl, 1Eh
    call draw_one_balloon
d_c:
    cmp byte [ballC_on], 1
    jne d_d
    mov dh, [ballC_y]
    mov dl, 55
    mov si, ballC_mid
    mov bl, 1Ch
    call draw_one_balloon
d_d:
    cmp byte [ballD_on], 1
    jne d_end
    mov dh, [ballD_y]
    mov dl, 74
    mov si, ballD_mid
    mov bl, 1Eh
    call draw_one_balloon
d_end:
    ret

draw_one_balloon:
    push dx
    mov ah, 02h
    mov bh, 0
    int 10h
    push si
    mov si, balloon_top
    call print_string_color
    pop si
    pop dx
    push dx
    inc dh
    mov ah, 02h
    mov bh, 0
    int 10h
    call print_string_color
    pop dx
    add dh, 2
    mov ah, 02h
    mov bh, 0
    int 10h
    push si
    mov si, balloon_bot
    call print_string_color
    pop si
    ret

erase_balloons:
    cmp byte [ballA_on], 1
    jne e_b
    call erase_ball_A
e_b:
    cmp byte [ballB_on], 1
    jne e_c
    call erase_ball_B
e_c:
    cmp byte [ballC_on], 1
    jne e_d
    call erase_ball_C
e_d:
    cmp byte [ballD_on], 1
    jne e_end
    call erase_ball_D
e_end:
    ret

erase_ball_A:
    mov dh, [ballA_y]
    mov dl, 10
    call erase_rect
    ret
erase_ball_B:
    mov dh, [ballB_y]
    mov dl, 35
    call erase_rect
    ret
erase_ball_C:
    mov dh, [ballC_y]
    mov dl, 55
    call erase_rect
    ret
erase_ball_D:
    mov dh, [ballD_y]
    mov dl, 74
    call erase_rect
    ret

erase_rect:
    mov cx, 3
el:
    mov ah, 02h
    mov bh, 0
    int 10h
    push cx
    mov ah, 09h
    mov al, ' '
    mov bl, 1Fh
    mov cx, 5
    int 10h
    pop cx
    inc dh
    loop el
    ret

draw_full_border:
    mov dh, 0
    mov dl, 0
    mov cx, 80
    call draw_row_border
    mov dh, 24
    mov dl, 0
    mov cx, 80
    call draw_row_border
    mov dh, 1
side_loop:
    cmp dh, 24
    je done_sides
    mov dl, 0
    call draw_char_border
    mov dl, 79
    call draw_char_border
    inc dh
    jmp side_loop
done_sides:
    ret

draw_row_border:
    push cx
    push dx
row_l:
    call draw_char_border
    inc dl
    loop row_l
    pop dx
    pop cx
    ret

draw_char_border:
    mov ah, 02h
    int 10h
    mov ah, 09h
    mov al, ' '
    mov cx, 1
    int 10h
    ret

game_over_seq:
    call sound_game_over

    mov ax, 0003h
    int 10h

    mov ax, 0600h
    mov bh, 4Fh
    xor cx, cx
    mov dx, 184Fh
    int 10h

    mov bl, 4Eh
    call draw_full_border

    mov ah, 02h
    mov bh, 0
    mov dh, 10
    mov dl, 35
    int 10h
    mov si, go_text
    mov bl, 4Fh
    call print_string_color

    mov ah, 02h
    mov bh, 0
    mov dh, 12
    mov dl, 32
    int 10h
    mov si, score_final
    mov bl, 4Fh
    call print_string_color

    mov ah, 02h
    mov bh, 0
    mov dh, 12
    mov dl, 44
    int 10h
    mov ax, [current_score]
    call print_num

    mov ah, 02h
    mov bh, 0
    mov dh, 15
    mov dl, 29
    int 10h
    mov si, exit_text
    mov bl, 4Eh
    call print_string_color

    xor ah, ah
    int 16h

    mov ax, 4C00h
    int 21h

print_string_color:
loop:
    lodsb
    cmp al, 0
    je done
    mov ah, 09h
    mov cx, 1
    int 10h
    push ax
    mov ah, 03h
    mov bh, 0
    int 10h
    inc dl
    mov ah, 02h
    mov bh, 0
    int 10h
    pop ax
    jmp loop
done:
    ret

print_num:
    push ax
    push bx
    push cx
    push dx

    mov cx, 0
    mov bx, 10

digit_loop:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz digit_loop

print_loop:
    pop dx
    add dl, '0'
    mov ah, 0Eh
    mov al, dl
    int 10h
    loop print_loop

    mov al, ' '
    int 10h

    pop dx
    pop cx
    pop bx
    pop ax
    ret


update_bg_music:
    push ax
    push bx
    push dx
    push si

  
    mov bx, [music_idx]
    
   
    cmp bx, 32 
    jl play_bg_note
    mov bx, 0 
    mov [music_idx], bx

play_bg_note:
    
    mov si, music_data
    mov ax, [si + bx]
    
   
    add bx, 2
    mov [music_idx], bx

  
    push ax 
    mov al, 0B6h
    out 43h, al
    pop ax 
    mov dx, ax
    out 42h, al
    mov al, dh
    out 42h, al

   
    in al, 61h
    or al, 00000011b
    out 61h, al

    pop si
    pop dx
    pop bx
    pop ax
    ret

stop_sound:
    push ax
    in al, 61h
    and al, 11111100b
    out 61h, al
    pop ax
    ret

sound_burst:
    mov cx, 0000h
    mov dx, 00F0h
    mov ax, 0050h
    call play_tone
    ret

sound_game_over:
    mov cx, 0000h
    mov dx, 0A00h
    mov ax, 03B0h
    call play_tone
    mov cx, 0000h
    mov dx, 0A00h
    mov ax, 04C0h
    call play_tone
    ret

play_tone:
    push ax
    push bx
    push cx
    push dx
    
    mov al, 0B6h
    out 43h, al

    mov dx, ax
    out 42h, al
    mov al, dh
    out 42h, al

    in al, 61h
    push ax
    or al, 00000011b
    out 61h, al

    mov ah, 86h
    int 15h

    pop ax
    and al, 11111100b
    out 61h, al
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret


title_str   db 'BALLOON POP GAME',0
anykey_str  db 'PRESS ANY KEY TO START',0

start_art_1 db '  o   o  ',0
start_art_2 db '    |    ',0
start_art_3 db '  \___/   ',0

header_str  db 'Ballon Game Screen',0
score_label db 'Score: ',0
time_label  db 'Time-> ',0

balloon_top db ' /\  ',0
ballA_mid   db '( A )',0
ballB_mid   db '( B )',0
ballC_mid   db '( C )',0
ballD_mid   db '( D )',0
balloon_bot db ' \/  ',0

go_text     db 'GAME OVER',0
score_final db 'FINAL SCORE:',0
exit_text   db 'PRESS ANY KEY TO EXIT',0

ballA_y db 0
ballB_y db 0
ballC_y db 0
ballD_y db 0
ballA_on db 0
ballB_on db 0
ballC_on db 0
ballD_on db 0

current_score dw 0
game_seconds db 60
tick_counter db 0
last_tick dw 0


music_idx dw 0
music_data:
    dw 4560, 4060, 3615, 3416, 3043, 2711, 2415, 2900 
    dw 2415, 2711, 3043, 3416, 3615, 4060, 4800, 9121 