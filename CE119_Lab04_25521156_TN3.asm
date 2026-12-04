.data
pairs:   .word 100,7, -1,10, 7,10, 25521156,10, 12345,0
end_pairs:
values:  .word 0,7,10,-1,25521156,1000000006
end_values:
magic_x: .word -1,25521156,9
buf:     .space 11
.text
.globl main
# main: khong tham so; in so lieu kiem thu, roi thoat.
# Dung $s0-$s1,$a0-$a1,$v0-$v1,$ra,HI,LO.
main:
        la    $s0, pairs
        la    $s1, end_pairs
div_next:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        divu  $a0, $a1
        mflo  $a0
        mfhi  $a1
        jal   print_pair
        addiu $s0, $s0, 8
        bne   $s0, $s1, div_next
        la    $s0, values
        la    $s1, end_values
str_next:
        lw    $a0, 0($s0)
        la    $a1, buf
        jal   utoa
        la    $a0, buf
        li    $v0, 4
        syscall
        li    $a0, 47
        li    $v0, 11
        syscall
        lw    $a0, 0($s0)
        li    $v0, 36
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $s0, $s0, 4
        bne   $s0, $s1, str_next
        li    $v0, 10
        syscall

# bench_utoa: mot lan doi so, khong in; sua hang li va dich jal de do.
# Khong tham so; dung $a0,$a1,$v0,$ra va thanh ghi cua thu tuc duoc goi.
bench_utoa:
        li    $a0, 0xffffffff
        la    $a1, buf
        jal   utoa
        li    $v0, 10
        syscall

# magic_demo: in 3 thuong dang thap phan bang phep nhan nghich dao.
# Khong tham so; dung $t0-$t3,$a0,$v0,HI,LO; thoat bang syscall.
magic_demo:
        la    $t0, magic_x
        li    $t1, 3
        li    $t2, 0xcccccccd
magic_next:
        lw    $t3, 0($t0)
        multu $t3, $t2
        mfhi  $a0
        srl   $a0, $a0, 3
        li    $v0, 36
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $t0, $t0, 4
        addiu $t1, $t1, -1
        bne   $t1, $zero, magic_next
        li    $v0, 10
        syscall

# divu_sw($a0=A,$a1=B): $v0=thuong, $v1=du; B=0 tra (-1,A).
# $t0:$v1 = so du, $t1:$t2 = so chia dich, $t3 = bo dem, $t4-$t5 = tam.
# Thu tuc la, 33 buoc khi B khac 0.
divu_sw:
        move  $v1, $a0
        beq   $a1, $zero, du_zero
        move  $t0, $zero
        move  $t1, $a1
        move  $t2, $zero
        move  $v0, $zero
        li    $t3, 33
du_loop:
        sll   $v0, $v0, 1
        sltu  $t4, $t0, $t1
        bne   $t4, $zero, du_shift
        bne   $t0, $t1, du_sub
        sltu  $t4, $v1, $t2
        bne   $t4, $zero, du_shift
du_sub:
        sltu  $t4, $v1, $t2
        subu  $v1, $v1, $t2
        subu  $t0, $t0, $t1
        subu  $t0, $t0, $t4
        ori   $v0, $v0, 1
du_shift:
        sll   $t5, $t1, 31
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t1, $t1, 1
        addiu $t3, $t3, -1
        bne   $t3, $zero, du_loop
        jr    $ra
du_zero:
        li    $v0, -1
        jr    $ra

# utoa($a0=x,$a1=buf): ghi chuoi ASCIIZ vao buf (>=11 byte), $v0=do dai.
# $s0=buf,$s1=so chu so. Dung $a0-$a2,$v0-$v1,$t0; luu $s0,$s1,$ra.
utoa:
        addiu $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        move  $s0, $a1
        move  $s1, $zero
ut_digit:
        li    $a1, 10
        jal   divu_sw
        addiu $v1, $v1, 48
        addu  $t0, $s0, $s1
        sb    $v1, 0($t0)
        addiu $s1, $s1, 1
        move  $a0, $v0
        bne   $a0, $zero, ut_digit
        sb    $zero, 1($t0)
        move  $a0, $s0
        move  $a1, $zero
        addiu $a2, $s1, -1
        jal   rev_range
        move  $v0, $s1
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra

# utoa_hw($a0=x,$a1=buf): ghi chuoi ASCIIZ vao buf (>=11 byte), $v0=do dai.
# $s0=buf,$s1=so chu so. Dung $a0-$a2,$v0-$v1,$t0; luu $s0,$s1,$ra. Dung ca HI,LO.
utoa_hw:
        addiu $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        move  $s0, $a1
        move  $s1, $zero
uth_digit:
        li    $a1, 10
        divu  $a0, $a1
        mflo  $v0
        mfhi  $v1
        addiu $v1, $v1, 48
        addu  $t0, $s0, $s1
        sb    $v1, 0($t0)
        addiu $s1, $s1, 1
        move  $a0, $v0
        bne   $a0, $zero, uth_digit
        sb    $zero, 1($t0)
        move  $a0, $s0
        move  $a1, $zero
        addiu $a2, $s1, -1
        jal   rev_range
        move  $v0, $s1
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra

# rev_range($a0=buf,$a1=l,$a2=r): dao tai cho tu l den r (ke ca hai dau).
# Thu tuc la LAB03, doi hai chi so sang dia chi truoc vong hoan doi.
# Khong tra gia tri; dung $a0,$a1,$t0-$t2.
rev_range:
        addu  $t0, $a0, $a1
        addu  $a1, $a0, $a2
        move  $a0, $t0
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

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
