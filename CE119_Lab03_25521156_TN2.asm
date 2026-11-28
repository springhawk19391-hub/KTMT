# CE119 Lab 03 - TN2 - MSSV 25521156
.data
personal: .asciiz "de quy can ngan xep de nho trang thai"
case1:    .asciiz "kien truc may tinh"
case2:    .asciiz "mips"
case3:    .asciiz ""
case4:    .asciiz "a bc def"
.align 2
cases:    .word case1, case2, case3, case4, 0

.text
.globl main
# main: khong nhan tham so; in 5 dong roi thoat.
# Thanh ghi: $s0 = con tro bang ca thu, $a0, $t0, $v0, $ra.
main:
        la    $a0, personal
        jal   reverse_words     # Lan goi truc tiep dung de doc khung o Bang 10
        la    $s0, cases
main_loop:
        lw    $a0, 0($s0)
        beq   $a0, $zero, main_last
        jal   reverse_words
        lw    $a0, 0($s0)
        jal   print_line
        addiu $s0, $s0, 4
        j     main_loop
main_last:
        la    $a0, personal
        jal   print_line        # In S(d) cuoi cung theo thu tu Bang 9
        li    $v0, 10
        syscall

# strlen($a0 = chuoi ASCIIZ): tra do dai trong $v0.
# Thanh ghi: $t0 = con tro, $t1 = byte dang xet. Thu tuc la.
strlen:
        move  $t0, $a0
strlen_loop:
        lbu   $t1, 0($t0)
        beq   $t1, $zero, strlen_done
        addiu $t0, $t0, 1
        j     strlen_loop
strlen_done:
        subu  $v0, $t0, $a0
        jr    $ra

# rev_range($a0 = dau, $a1 = cuoi): dao doan dong; khong tra gia tri.
# Thanh ghi: $a0, $a1, $t0 = dieu kien, $t1, $t2 = hai byte. Thu tuc la.
rev_range:
        sltu  $t0, $a0, $a1
        beq   $t0, $zero, rr_done
rr_swap:
        lbu   $t1, 0($a0)
        lbu   $t2, 0($a1)
        sb    $t2, 0($a0)
        sb    $t1, 0($a1)
        addiu $a0, $a0, 1
        addiu $a1, $a1, -1
        sltu  $t0, $a0, $a1
        bne   $t0, $zero, rr_swap
rr_done:
        jr    $ra

# reverse_words($a0 = chuoi ASCIIZ): dao thu tu tu tai cho; khong tra gia tri.
# $s0 = dau tu, $s1 = con tro duyet, $s2 = dia chi byte NUL.
# Dung $a0, $a1, $v0, $t0, $t1; bao toan $s0-$s2, $ra, $sp.
reverse_words:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        jal   strlen
        beq   $v0, $zero, rw_done
        addu  $s2, $s0, $v0
        move  $a0, $s0
        addiu $a1, $s2, -1
        jal   rev_range
        move  $s1, $s0
rw_scan:
        beq   $s1, $s2, rw_boundary
        lbu   $t0, 0($s1)
        li    $t1, 32
        beq   $t0, $t1, rw_boundary
        addiu $s1, $s1, 1
        j     rw_scan
rw_boundary:
        beq   $s0, $s1, rw_next  # Bo qua khoang rong giua hai dau cach
        move  $a0, $s0
        addiu $a1, $s1, -1
        jal   rev_range
rw_next:
        beq   $s1, $s2, rw_done
        addiu $s1, $s1, 1
        move  $s0, $s1
        j     rw_scan
rw_done:
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

# print_line($a0 = chuoi): in |chuoi| va xuong dong; khong tra gia tri.
# Thanh ghi: $t0 = dia chi chuoi, $a0, $v0. Thu tuc la.
print_line:
        move  $t0, $a0
        li    $v0, 11
        li    $a0, 124
        syscall
        li    $v0, 4
        move  $a0, $t0
        syscall
        li    $v0, 11
        li    $a0, 124
        syscall
        li    $a0, 10
        syscall
        jr    $ra
