# CE119 Lab 03 - TN1 - MSSV 25521156
.data
msg:    .asciiz "Ket qua: "
.text
.globl main
# main: khong nhan tham so; in ket qua roi thoat. Dung $a0, $v0, $s0, $ra.
main:
        li    $a0, 5            # x = 5
        jal   outer             # v0 = outer(5)
        move  $s0, $v0
        li    $v0, 4
        la    $a0, msg
        syscall
        move  $a0, $s0
        li    $v0, 1
        syscall
        li    $v0, 10
        syscall
# outer($a0 = x): tra $v0 = inner(x) + 1. Bao toan $ra va $sp.
outer:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)
        jal   inner
        addi  $v0, $v0, 1
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra
# inner($a0 = x): tra $v0 = 2*x. Chi doc $a0 va $ra; ghi $v0.
inner:
        add   $v0, $a0, $a0
        jr    $ra
