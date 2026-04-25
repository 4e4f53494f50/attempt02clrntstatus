;this code calls a NtQueryPortInformationProcess which apparently is a dead function that always returns success. Only works on Win11 probably.
;I originally tried calling NtQuerySystemInformation to cause an NTSTATUS error (which seems impossible without crashing with the APIs I tried, including that one), but I messed up the offsets, which led to me calling NtQueryPortInformation.
;I am mainly looking to see if it can clear NTSTATUS errors when debugging because sometimes WinDbg starts with an NTSTATUS error, but when I actually need an error, it decided to run perfectly. 
;To run this code, you probably already have the dev x64 prompt and MSVC in your path, so you likely have ml64
;Commands are 'ml64 program.asm /c /Zi' followed by 'link.exe program.obj /SUBSYSTEM:CONSOLE /ENTRY:MAIN /DEBUG'.
;You can step through the code. Watch rsi because that will have the address, and then it will jump to rsi, and you should be able to verify that is the API being called.
;You will need a debugger because there is an int 3 instruction. You can press g twice and it should stop right as you enter the part getting the address of the API.
;Looking to see if it clears an NTSTATUS error 'LastStatusError' in WinDbg Preview.

.CODE
MAIN		PROC

sub		rsp, 308h

mov		rcx, gs:[60h]
mov		rcx, [rcx + 18h]
mov		rcx, [rcx + 10h]
mov		rcx, [rcx]
mov		rcx, [rcx + 30h]

mov		QWORD PTR[rsp + 200h], rcx


mov		rdx, 0000000000040000h
;spec sig

pxor	xmm0, xmm0
vpxor		ymm0, ymm0, ymm0
vpxor		ymm1, ymm1, ymm1
vpxor		ymm2, ymm2, ymm2
vpxor		ymm3, ymm3, ymm3
vpxor		ymm4, ymm4, ymm4
vpxor		ymm5, ymm5, ymm5
vpxor		ymm6, ymm6, ymm6
vpxor		ymm7, ymm7, ymm7

movq		xmm0, rdx
movlhps		xmm0, xmm0

vpbroadcastq ymm1, xmm0

mov			rax, 18h 
xor			r13, r13 
xor			r14, r14
add			rcx, 120h 

atestingLoop:
	
	vmovups		ymm2, YMMWORD PTR[rcx]
	vpcmpeqq	ymm3, ymm2, ymm1
	vpmovmskb	r13d, ymm3
	bsr			r14, r13 
	test		r13, r13 
	jnz			found
	
	add			rcx, 20h 
	sub			rax, 1 
	test		rax, rax 
	jz			over
	jmp			atestingLoop

	found:
		add		r14, 1 
		add		rcx, r14
		vmovups	ymm1, YMMWORD PTR[rcx] 
		mov		rdx, 0000000000001000h 
		movq		xmm0, rdx
		movlhps		xmm0, xmm0
		vpbroadcastq	ymm1, xmm0
		vpcmpeqd	ymm4, ymm2, ymm1
		vpmovmskb	r13d, ymm4
		test		r13, r13
		jnz			next 
		jz			over 
		
next:
		popcnt	rdx, QWORD PTR[rcx] 
		lea		rax, [rcx + 8]
		popcnt	r10, [rax]
		cmp		edx, r10d
		cmovne	rcx, rax 
		jne		next1
		add		rcx, 8 
		jmp		next	
		
		next1:
			int		3
		
			mov		QWORD PTR[rsp + 208h], rcx
			
			mov		eax, DWORD PTR[rax]
			mov		r13, QWORD PTR[rsp + 200h]
			lea		rdi, [r13 + rax] 
			mov		rsi, 20ah 
			shl		rsi, 2 
			
			mov		esi, DWORD PTR[rsi + rdi]
			add		rsi, r13 
			
			mov		rcx, 0
			lea		rdx, [rsp + 210h]
			mov		r8,  4h
			xor		r9, r9
			jmp		rsi

add		rsp, 308h
ret
over:
MAIN	ENDP
END
