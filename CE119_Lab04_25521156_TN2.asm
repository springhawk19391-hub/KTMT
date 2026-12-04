.data
pairs: .word -1, -1, 0x80000000, 0x80000000, 0x7fffffff, 0x80000000
       .word 25521156, 25521156, -25521156, 25521156
end_pairs:
.text
.globl main
# main: khong tham so; in tich cao/thap. Dung $s0-$s1,$a0-$a1,$v0-$v1,$ra,HI,LO.
main:
        la    $s0, pairs
        la    $s1, end_pairs
mul_next:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        multu $a0, $a1
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        mult  $a0, $a1
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        addiu $s0, $s0, 8
        bne   $s0, $s1, mul_next
        li    $v0, 10
        syscall

# bench_mul: diem vao do doc lap, tham so la 2 hang li; ket thuc bang syscall.
# Dung $a0,$a1,$ra,$v0,$v1 va thanh ghi tam cua multu_sw.
bench_mul:
        li    $a0, 25521156
        li    $a1, 25521156
        jal   multu_sw
        li    $v0, 10
        syscall

# bench_hw: do toan chuong trinh N*N; tich cao/thap vao $v1/$t0 truoc khi thoat.
# Dung $a0,$a1,$v0,$v1,$t0,HI,LO; khong nhan tham so.
bench_hw:
        li    $a0, 25521156
        li    $a1, 25521156
        multu $a0, $a1
        mfhi  $v1
        mflo  $t0
        li    $v0, 10
        syscall

# multu_sw($a0=A,$a1=B): tra tich 64 bit trong $v1:$v0.
# $t1:$t0 = so bi nhan, $t2 = so nhan, $t3 = so vong con lai.
# $t4 = bit dich/bit kiem tra, $t5 = carry. Thu tuc la.
multu_sw:
        move  $t0, $a0
        move  $t1, $zero
        move  $t2, $a1
        li    $t3, 32
        move  $v0, $zero
        move  $v1, $zero
mu_loop:
        andi  $t4, $t2, 1
        beq   $t4, $zero, mu_shift
        addu  $v0, $v0, $t0
        sltu  $t5, $v0, $t0
        addu  $v1, $v1, $t1
        addu  $v1, $v1, $t5
mu_shift:
        srl   $t4, $t0, 31
        sll   $t1, $t1, 1
        or    $t1, $t1, $t4
        sll   $t0, $t0, 1
        srl   $t2, $t2, 1
        addiu $t3, $t3, -1
        bne   $t3, $zero, mu_loop
        jr    $ra

# mult_sw($a0=A,$a1=B): tra tich co dau 64 bit trong $v1:$v0.
# Dung $t0,$t1,$s0 (dau tich); cat va khoi phuc $s0,$ra.
mult_sw:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        sra   $t0, $a0, 31
        sra   $t1, $a1, 31
        xor   $s0, $t0, $t1
        xor   $a0, $a0, $t0
        subu  $a0, $a0, $t0
        xor   $a1, $a1, $t1
        subu  $a1, $a1, $t1
        jal   multu_sw
        beq   $s0, $zero, ms_done
        subu  $v0, $zero, $v0
        sltu  $t0, $zero, $v0   # muon khi nua thap khac 0
        subu  $v1, $zero, $v1
        subu  $v1, $v1, $t0
ms_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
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
