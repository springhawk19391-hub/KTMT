# CE119 Lab 03 - Mo rong - MSSV 25521156
.data
n:      .word 17
prefix: .asciiz "F("
equal:  .asciiz ") = "

.text
.globl main
# main: khong nhan tham so; doc n, in F(n), roi thoat.
# Thanh ghi: $a0, $v0, $s0 (ket qua), $ra.
main:
        lw    $a0, n
        jal   fib_opt
        move  $s0, $v0
        la    $a0, prefix
        li    $v0, 4
        syscall
        lw    $a0, n
        li    $v0, 1
        syscall
        la    $a0, equal
        li    $v0, 4
        syscall
        move  $a0, $s0
        li    $v0, 1
        syscall
        li    $v0, 11
        li    $a0, 10
        syscall
        li    $v0, 10
        syscall

# fib_opt($a0 = n >= 0): tra F(n) trong $v0.
# $s0 = n goc, $s1 = F(n-1), $t0 = dieu kien. Bao toan $s0, $s1, $ra, $sp.
fib_opt:
        sltiu $t0, $a0, 2
        beq   $t0, $zero, fo_split
        move  $v0, $a0
        jr    $ra              # Nhanh co so chua cap khung
fo_split:
        addiu $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        move  $s0, $a0
        addiu $a0, $s0, -1
        jal   fib_opt
        move  $s1, $v0
        addiu $a0, $s0, -2
        jal   fib_opt
        addu  $v0, $s1, $v0
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra
