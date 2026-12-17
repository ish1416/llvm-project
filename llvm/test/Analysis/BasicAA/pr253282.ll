; RUN: opt -passes=aa-eval -print-all-alias-modref-info -disable-output < %s 2>&1 | FileCheck %s

; Ensure multiplyByScaleNoWrap accounts for SExtBits when ZExtBits > 0 so
; zext(sext(V)) * Scale + Offset wrapping mod 2^64 is not falsely reported as NoAlias.

define void @zext_sext_wrapping_scale(ptr %buf, i8 %x) {
; CHECK-LABEL: Function: zext_sext_wrapping_scale: 2 pointers, 0 call sites
; CHECK: MayAlias: i32* %buf, i32* %p1
  %s = sext i8 %x to i32
  %z = zext i32 %s to i64
  %mul = mul i64 %z, 17179869188
  %off = add i64 %mul, 4
  %p1 = getelementptr i8, ptr %buf, i64 %off
  load i32, ptr %buf, align 4
  load i32, ptr %p1, align 4
  ret void
}
