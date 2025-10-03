section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string


section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:

push rbp
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rcx,99
.print_loop:
    xor rdx, rdx
    mov r8, 10
    div r8
    add dl, '0'
    mov byte [buffer + rcx], dl
    sub rcx, 1
    test rax, rax
    jnz .print_loop
    mov rax, 1
    mov rdi, 1
    lea rsi, [buffer + rcx + 1]
    mov r13, 99
    sub r13, rcx
    mov rdx, r13
    syscall

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi

    push rbp
    push rbx
    push r12
    push r13
    push r14
    push r15


    mov r12, rax    ; from rod character
    mov r13, rdi    ; to rod character

    mov rax, 1
    mov rdi, 1
    mov rsi, from_str
    mov rdx, from_len
    syscall

    

    
    mov rax, 1
    mov rdi, 1
    mov rsi, r12
    mov rdx, 1
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, to_str
    mov rdx, to_len
    syscall

    

    mov rax, 1
    mov rdi, 1
    mov rsi,r13
    mov rdx, 1
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
hanoi:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }
    push rbp
    
    push rbx
    push r12
    push r13
    push r14
    push r15

    
    mov r12,rax ;r12=n
    mov r13,rdi ;r13=A from
    mov r14,rsi ;r14=B to
    mov r15,rdx ;r15=C aux
    cmp r12,1
    jne .notequal

    ;printing stuff
    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11

    
   mov rdi,1
   mov rsi,shifted_disk
   mov rdx,13
   syscall
   mov rax,1
    call printNum
    mov rax, r13    ; from rod
    mov rdi, r14    ; to rod
    call printFromAndTo

    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    jmp .return  ;then return
    

    .notequal:

    push rdi
    push rsi
    push rdx
    push rcx
    
    push r8
    push r9
    push r10
    push r11
    

    mov rax,r12 ; rax=n-1
    sub rax,1
    mov rdi,r13 ;rdi is from
    mov rsi,r15 ; rsi place is aux
    mov rdx, r14   ; rdx place is to
    call hanoi
    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi

   

   push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11
    ;printing stuff
   
    mov rax,1 
   mov rdi,1
   mov rsi,shifted_disk
   mov rdx,13
   syscall
   
   mov rax,r12
   call printNum
   
    mov rax, r13    ; from rod
mov rdi, r14    ; to rod
call printFromAndTo

     pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi




    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11
    

    
    mov rax,r12 ; rax=n-1
    sub rax,1
    mov rdi,r15 ;rdi is aux
    mov rsi,r14 ; rsi place is to
    mov rdx, r13  ; rdx place is from
    call hanoi


    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi
    
.return:
   pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    
    pop rbp
    ret


    




;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')
    mov rax,0
    mov rdi,0
    mov rsi,input_buf
    mov rdx,20
    syscall
 
    mov rsi, input_buf  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .done1
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:
    
    mov rdi,a_rod
    mov rsi,b_rod
    mov rdx,c_rod
    call hanoi



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall
