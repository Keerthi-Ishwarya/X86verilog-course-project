section .data

complex1:
    complex1_name db 'a'
    complex1_pad  db 7 dup(0)  
    complex1_real dq 1.0
    complex1_img  dq 2.5

complex2:
    complex2_name db 'b'
    complex2_pad  db 7 dup(0)  
    complex2_real dq 3.5
    complex2_img  dq 4.0

polar_complx:
    polar_complx_name db 'c'
    polar_complx_pad db 7 dup(0)
    polar_complx_mag dq 10.0
    polar_complx_ang dq 0.0001

fmt db "%s => %f %f", 10, 0     ;
label_polar2rect db "Testing polars to rectangular",0
label_exp db "Testing exp",0
label_sin db "Testing sin",0
label_cos db "Testing cos",0

;;;;;;;;;;;;;
six dq 6.0,0
two dq 2.0,0
one dq 1.0,0
temp dq 0.0,0
fact5 dq 120.0,0 ;5!
fact4 dq 24.0,0 ;4!
fact6 dq 720.0,0 ;6!
fact7 dq 5040.0,0 ;7!    

;;;; Fill other constants needed 
;;;;;;;;;;;;;

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx,print_float
    global main

main:
    push rbp
    
    ; --- Test: Polar to Rectangular ---
    lea rdi, [polar_complx]         ; pointer to input polar struct
    lea rsi, [temp_cmplx]     ; pointer to output rect struct
    
    call polars_to_rect

    lea rdi, [label_polar2rect]
    lea rsi, [temp_cmplx]
    call print_cmplx          ; should show converted rectangular form

    ; --- Test: exp ---
    movups xmm0, [two]
    mov rdi, 0x6

    call exp

    movups [temp],xmm0 
    lea rdi, [label_exp]
    lea rsi , [temp]
    call print_float

    ; --- Test: sin ---
    movups xmm0, [two]

    call sin

    movups [temp],xmm0 
    lea rdi, [label_sin]
    lea rsi , [temp]
    call print_float

    ; --- Test: cos ---
    movups xmm0, [two]
    call cos

    movups [temp],xmm0 
    lea rdi, [label_cos]
    lea rsi , [temp]
    call print_float

    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FILL FUNCTIONS BELOW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
polars_to_rect:
;rdi=complex_poalr
;rsi=complex_rect
mov r13,rdi
mov r14,rsi
movsd xmm0,qword [r13+16];angle=xmm1
call cos
movsd xmm5,qword [r13+8]; xmm0=r
mulsd xmm0,xmm5; r*cos(angle)
movsd qword [r14+8],xmm0;real=r*cos(angle)


movsd xmm0,qword [r13+16];angle

call sin
movsd xmm5,qword [r13+8];xmm0=r
mulsd xmm0,xmm5; r*sin(angle)
movsd qword [r14+16],xmm0;img=r*sin(angle)

ret
;-------------------------------------------------
exp:

;rdi=power
;xmm0=base
;final have to return xmm0..base^power
;mov rax,0 ;rax=counter=i
mov rcx,rdi  ;rcx=pow
cmp rcx,0  ;if pow==0..return 1.0
jne .exp_loop
movsd xmm0,qword [one];
ret


.exp_loop:

 movsd xmm1,qword [one] ;xmm1=1.0=temp
 xor rax,rax ;rax=0=i
for_loop:
    
    

    cmp rax,rcx
    jge .end_loop
    mulsd xmm1,xmm0
    inc rax
    jmp for_loop
.end_loop:
movsd xmm0,xmm1
ret
    
;-------------------------------------------------
sin:
;xmm0..thita=x

movsd xmm2,xmm0;xmm2=x
movsd xmm3,xmm2;xmm3=x..accumulator

movsd xmm0,xmm2 ;xmm0=x
mov rdi,3;rdi=power
call exp ;xmm0=x^3
movsd xmm4,qword [six];xmm4=3!
divsd xmm0,xmm4 ;xmm0=x^3/3!
subsd xmm3,xmm0 ;xmm3=x - x^3/3!

movsd xmm0,xmm2;xmmm0=x
mov rdi,5;rdi=power
call exp ;xmm0=x^5
movsd xmm4,qword [fact5];xmm4=5!
divsd xmm0,xmm4 ;xmm0=x^5/5!
addsd xmm3,xmm0; xmm3=x - x^3/3! + x^5/5!

movsd xmm0,xmm2;xmm0=x
mov rdi,7;rsi=power
call exp ;xmm0=x^7
movsd xmm4,qword [fact7];xmm4=7!
divsd xmm0,xmm4 ;xmm0=x^7/7!
subsd xmm3,xmm0
movsd xmm0,xmm3
ret


cos:
;xmm0=x
movsd xmm2,xmm0;xmm2=x
movsd xmm3,qword [one];xmm3=1.0..accumulator
movsd xmm0,xmm2 ;xmm0=x
mov rdi,2;rsi=power
call exp ;xmm0=x^2

movsd xmm4,qword [two];xmm4=2!
divsd xmm0,xmm4 ;xmm0=x^2/2!
subsd xmm3,xmm0
movsd xmm0,xmm2;xmm0=x
mov rdi,4;rdi=power
call exp ;xmm0=x^4
movsd xmm4,qword [fact4];xmm4=4!
divsd xmm0,xmm4 ;xmm0=x^4/4!
addsd xmm3,xmm0

movsd xmm0,xmm2;xmm0=x
mov rdi,6;rdi=power
call exp ;xmm0=x^6
movsd xmm4,qword [fact6];xmm4=6!
divsd xmm0,xmm4 ;xmm0=x^6/6!
subsd xmm3,xmm0
movsd xmm0,xmm3
ret
;-------------------------------------------------
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CODE ENDS HERE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
