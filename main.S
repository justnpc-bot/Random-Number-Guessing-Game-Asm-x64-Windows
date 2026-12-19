.global main

.section .rodata
flag: .asciz "flag\n"
flag_len = . - flag

prompt: .asciz ">>> "
prompt_len = . - prompt

win: .asciz "Correct!\n"
win_len = . - win

less: .asciz "Too small\n"
less_len = . - less

greater: .asciz "Too big\n"
greater_len = . - greater

.section .bss
	.lcomm hstdin, 8
	.lcomm hstdout, 8
	.lcomm seed, 8
	.lcomm rand_num, 4

.section .text
main:
	push %rbp
	mov %rsp, %rbp
	sub $32, %rsp

	mov $-10, %rcx
	call GetStdHandle
	mov %rax, hstdin(%rip)
	
	mov $-11, %rcx
	call GetStdHandle
	mov %rax, hstdout(%rip)
	
	xor %rcx, %rcx
	lea seed(%rip), %rdx
	mov $8, %r8
	mov $2, %r9
	call BCryptGenRandom
	
	mov seed(%rip), %rax
	xor %rdx, %rdx
	mov $100, %rcx
	div %rcx
	mov %rdx, rand_num(%rip)
	
.loop1:
	call GetProcessedInput
	cmp rand_num(%rip), %rax
	jg .TooBig
	jl .TooSmall
	
	mov hstdout(%rip), %rcx
	lea win(%rip), %rdx
	mov $win_len, %r8
	xor %r9, %r9
	call WriteFile
	jmp .suicide
	
.TooBig:
	mov hstdout(%rip), %rcx
	lea greater(%rip), %rdx
	mov $greater_len, %r8
	xor %r9, %r9
	call WriteFile
	jmp .loop1

.TooSmall:
	mov hstdout(%rip), %rcx
	lea less(%rip), %rdx
	mov $less_len, %r8
	xor %r9, %r9
	call WriteFile
	jmp .loop1

.suicide:
	xor %ecx, %ecx
	call ExitProcess
	
	leave
	ret

/*TODO: DON'T TRUST USER*/
GetProcessedInput:
	push %rbp
	mov %rsp, %rbp
	sub $48, %rsp
	
	mov hstdout(%rip), %rcx
	lea prompt(%rip), %rdx
	mov $prompt_len, %r8
	xor %r9, %r9
	call WriteFile
	
	mov hstdin(%rip), %rcx
	mov %rsp, %rdx
	mov $4, %r8
	xor %r9, %r9
	call ReadFile
	
	mov %rsp, %rcx
	call StrToIntA
	
	leave
	ret

/*
DEBUG FUNCTION
PrintFlag:
	push %rbp
	mov %rsp, %rbp
	sub $32, %rsp
	
	push %rax
	mov hstdout(%rip), %rcx
	lea flag(%rip), %rdx
	mov $flag_len, %r8
	xor %r9, %r9
	call WriteFile
	pop %rax
	
	leave
	ret
*/
