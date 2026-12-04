.data
pairs: .word 0x7fffffff, 1, 0xffffffff, 1, 0x80000000, 0x80000000
       .word 1, 2, 0x12345678, 0x6dcba988
end_pairs:
.text
.globl main
# main: khong co tham so; in tong va ma co cua 5 cap, roi thoat.
# Dung $s0-$s1 cho bang cap so, $a0-$a1, $v0-$v1, $ra.
main:
        la    $s0, pairs
        la    $s1, end_pairs
add_next:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   add_flags
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair
        addiu $s0, $s0, 8
        bne   $s0, $s1, add_next
        li    $v0, 10
        syscall

# add_flags(A=$a0,B=$a1): $v0=tong modulo 2^32; $v1=C+2*V.
# Dung $t0,$t1; thu tuc la, 9 lenh ke ca jr.
add_flags:
        addu  $v0, $a0, $a1
        sltu  $v1, $v0, $a0
        xor   $t0, $a0, $v0
        xor   $t1, $a1, $v0
        and   $t0, $t0, $t1
        srl   $t0, $t0, 31
        sll   $t0, $t0, 1
        or    $v1, $v1, $t0
        jr    $ra

# probe_add: diem vao thu nghiem doc lap; khong tham so, quan sat $t2.
# Dung $t0-$t2, $v0; add co the dung tai ngoai le tran.
probe_add:
        li    $t0, 0x7fffffff
        li    $t1, 1
        add   $t2, $t0, $t1
        li    $v0, 10
        syscall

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
