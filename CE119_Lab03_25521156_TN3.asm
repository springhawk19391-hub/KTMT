# CE119 Lab 03 - TN3 - MSSV 25521156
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
        jal   fib_rec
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

# fib_rec($a0 = n >= 0): tra F(n) trong $v0.
# $s0 = n goc, $s1 = F(n-1), $t0 = dieu kien. Bao toan $s0, $s1, $ra, $sp.
fib_rec:
        addiu $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        sltiu $t0, $a0, 2
        beq   $t0, $zero, fr_split
fr_base:
        move  $v0, $a0
        j     fr_done
fr_split:
        move  $s0, $a0
        addiu $a0, $s0, -1
        jal   fib_rec
        move  $s1, $v0
        addiu $a0, $s0, -2
        jal   fib_rec
        addu  $v0, $s1, $v0
fr_done:
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra

# fib_iter: tinh F(n) bang vong lap
# Tham so : $a0 = n    Tra ve : $v0 = F(n)
# Thanh ghi: $t0-$t3 (thu tuc la)
fib_iter:
        move  $v0, $zero        # a = F(0)
        li    $t0, 1            # b = F(1)
        move  $t1, $zero        # i = 0
fi_loop:
        slt   $t2, $t1, $a0
        beq   $t2, $zero, fi_done
        addu  $t3, $v0, $t0     # a + b
        move  $v0, $t0
        move  $t0, $t3
        addiu $t1, $t1, 1
        j     fi_loop
fi_done:
        jr    $ra
