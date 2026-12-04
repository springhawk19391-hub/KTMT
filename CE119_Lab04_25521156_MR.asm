.data
pairs: .word 7,2, -7,2, 7,-2, -7,-2, 0x80000000,-1
end_pairs:
values: .word 0, -7, 25521156, -25521156, 0x80000000, 0x7fffffff
end_values:
buf: .space 12
.text
.globl main
# main: khong tham so; in cap thuong/du (mem roi cung), sau do in chuoi itoa.
# Dung $s0-$s1,$a0-$a1,$v0-$v1,$ra,HI,LO.
main:
        la    $s0, pairs
        la    $s1, end_pairs
mr_next:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   div_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_signed_pair
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        div   $a0, $a1
        mflo  $a0
        mfhi  $a1
        jal   print_signed_pair
        addiu $s0, $s0, 8
        bne   $s0, $s1, mr_next
        la    $s0, values
        la    $s1, end_values
mr_str:
        lw    $a0, 0($s0)
        la    $a1, buf
        jal   itoa
        la    $a0, buf
        li    $v0, 4
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $s0, $s0, 4
        bne   $s0, $s1, mr_str
        li    $v0, 10
        syscall

# print_signed_pair($a0=q,$a1=r): in q va r co dau tren mot dong.
# Khong tra gia tri; dung $a0,$v0. Thu tuc la.
print_signed_pair:
        li    $v0, 1
        syscall
        li    $a0, 32
        li    $v0, 11
        syscall
        move  $a0, $a1
        li    $v0, 1
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        jr    $ra

# div_sw($a0=A,$a1=B): $v0=q, $v1=r, q cat ve 0, r cung dau A neu r khac 0.
# B=0: (-1,A). MIN/-1: tra word 0x80000000 va du 0.
# $s0=mat na dau A,$s1=mat na dau q; dung $t0. Luu $s0,$s1,$ra.
div_sw:
        beq   $a1, $zero, ds_zero
        addiu $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        sra   $s0, $a0, 31
        sra   $t0, $a1, 31
        xor   $s1, $s0, $t0
        xor   $a0, $a0, $s0
        subu  $a0, $a0, $s0
        xor   $a1, $a1, $t0
        subu  $a1, $a1, $t0
        jal   divu_sw
        xor   $v0, $v0, $s1
        subu  $v0, $v0, $s1
        xor   $v1, $v1, $s0
        subu  $v1, $v1, $s0
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra
ds_zero:
        move  $v1, $a0
        li    $v0, -1
        jr    $ra

# itoa($a0=x,$a1=buf >=12 byte): tra do dai ke ca dau tru trong $v0.
# Dung $t0,$s0 (co dau tru),$ra; luu va khoi phuc $s0,$ra.
itoa:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        slt   $s0, $a0, $zero
        beq   $s0, $zero, it_digits
        li    $t0, 45
        sb    $t0, 0($a1)
        addiu $a1, $a1, 1
        subu  $a0, $zero, $a0
it_digits:
        jal   utoa
        addu  $v0, $v0, $s0
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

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
