// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
// INCLUDE-FILE: toolchain/testing/testdata/min_prelude/int.carbon
// EXTRA-ARGS: --target=x86_64-pc-windows-msvc19.33.0
//
// AUTOUPDATE
// TIP: To test this file alone, run:
// TIP:   bazel test //toolchain/testing:file_test --test_arg=--file_tests=toolchain/lower/testdata/interop/cpp/windows_msvc_template.carbon
// TIP: To dump output, run:
// TIP:   bazel run //toolchain/testing:file_test -- --dump_output --file_tests=toolchain/lower/testdata/interop/cpp/windows_msvc_template.carbon

// Verify that C++ template functions and class template methods imported from
// headers and inline C++ compile and lower cleanly when targeting
// `x86_64-pc-windows-msvc` (where Clang defaults to delayed template parsing
// prior to C++20), alongside `dllimport` declarations.

// --- msvc_template.h

template <typename T>
T Add(T a, T b) {
  return a + b;
}

template <typename T>
struct Box {
  T value;
  Box(T v) : value(v) {}
  ~Box() { value = 0; }
  T get() const { return value; }
};

// --- use_msvc_template.carbon

library "[[@TEST_NAME]]";

import Cpp library "msvc_template.h";
import Cpp inline '''
template <typename T>
T Double(T x) {
  return x + x;
}

extern "C" __declspec(dllimport) int __stdcall ExternalValue();
''';

fn Run() -> i32 {
  var b: Cpp.Box(i32) = Cpp.Box(i32).Box(10);
  return Cpp.Add(Cpp.Add(b.get(), Cpp.Double(11)), Cpp.ExternalValue());
}

// CHECK:STDOUT: ; ---
// CHECK:STDOUT: ; ModuleID = 'use_msvc_template.carbon'
// CHECK:STDOUT: source_filename = "use_msvc_template.carbon"
// CHECK:STDOUT: target datalayout = "e-m:w-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
// CHECK:STDOUT: target triple = "x86_64-pc-windows-msvc19.33.0"
// CHECK:STDOUT:
// CHECK:STDOUT: %struct.Box = type { i32 }
// CHECK:STDOUT:
// CHECK:STDOUT: $"??$Double@H@@YAHH@Z" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $"??$Add@H@@YAHHH@Z" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $"??1?$Box@H@@QEAA@XZ" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $_CSelfDestruct.Core.b30d8cf54a857e54 = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $"??0?$Box@H@@QEAA@H@Z" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $"?get@?$Box@H@@QEBAHXZ" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define i32 @main() #0 !dbg !38 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %b.var = alloca [4 x i8], align 4, !dbg !41
// CHECK:STDOUT:   call void @llvm.lifetime.start.p0(ptr %b.var), !dbg !41
// CHECK:STDOUT:   call void @"??0?$Box@H@@QEAA@H@Z.carbon_thunk._"(i32 10, ptr %b.var), !dbg !42
// CHECK:STDOUT:   %get__carbon_thunk.call = call i32 @"?get@?$Box@H@@QEBAHXZ.carbon_thunk._"(ptr %b.var), !dbg !44
// CHECK:STDOUT:   %Double.call = call i32 @"??$Double@H@@YAHH@Z"(i32 11), !dbg !45
// CHECK:STDOUT:   %Add.call.loc16_49 = call i32 @"??$Add@H@@YAHHH@Z"(i32 %get__carbon_thunk.call, i32 %Double.call), !dbg !46
// CHECK:STDOUT:   %ExternalValue.call = call i32 @ExternalValue(), !dbg !47
// CHECK:STDOUT:   %Add.call.loc16_71 = call i32 @"??$Add@H@@YAHHH@Z"(i32 %Add.call.loc16_49, i32 %ExternalValue.call), !dbg !48
// CHECK:STDOUT:   call void @_CSelfDestruct.Core.b30d8cf54a857e54(ptr %b.var), !dbg !41
// CHECK:STDOUT:   ret i32 %Add.call.loc16_71, !dbg !49
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: alwaysinline mustprogress uwtable
// CHECK:STDOUT: define internal void @"??0?$Box@H@@QEAA@H@Z.carbon_thunk._"(i32 noundef %v, ptr noundef %return) #1 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %return.addr = alloca ptr, align 8
// CHECK:STDOUT:   %v.addr = alloca i32, align 4
// CHECK:STDOUT:   store ptr %return, ptr %return.addr, align 8
// CHECK:STDOUT:   store i32 %v, ptr %v.addr, align 4
// CHECK:STDOUT:   %0 = load ptr, ptr %return.addr, align 8
// CHECK:STDOUT:   %1 = load i32, ptr %v.addr, align 4
// CHECK:STDOUT:   %call = call noundef ptr @"??0?$Box@H@@QEAA@H@Z"(ptr noundef nonnull align 4 dereferenceable(4) %0, i32 noundef %1)
// CHECK:STDOUT:   ret void
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: alwaysinline mustprogress uwtable
// CHECK:STDOUT: define internal noundef i32 @"?get@?$Box@H@@QEBAHXZ.carbon_thunk._"(ptr noundef nonnull align 4 dereferenceable(4) %this) #1 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %this.addr = alloca ptr, align 8
// CHECK:STDOUT:   store ptr %this, ptr %this.addr, align 8
// CHECK:STDOUT:   %0 = load ptr, ptr %this.addr, align 8, !nonnull !57, !align !58
// CHECK:STDOUT:   %call = call noundef i32 @"?get@?$Box@H@@QEBAHXZ"(ptr noundef nonnull align 4 dereferenceable(4) %0)
// CHECK:STDOUT:   ret i32 %call
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: mustprogress nounwind uwtable
// CHECK:STDOUT: define linkonce_odr dso_local noundef i32 @"??$Double@H@@YAHH@Z"(i32 noundef %x) #2 comdat {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %x.addr = alloca i32, align 4
// CHECK:STDOUT:   store i32 %x, ptr %x.addr, align 4
// CHECK:STDOUT:   %0 = load i32, ptr %x.addr, align 4
// CHECK:STDOUT:   %1 = load i32, ptr %x.addr, align 4
// CHECK:STDOUT:   %add = add i32 %0, %1
// CHECK:STDOUT:   ret i32 %add
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: mustprogress nounwind uwtable
// CHECK:STDOUT: define linkonce_odr dso_local noundef i32 @"??$Add@H@@YAHHH@Z"(i32 noundef %a, i32 noundef %b) #2 comdat {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %b.addr = alloca i32, align 4
// CHECK:STDOUT:   %a.addr = alloca i32, align 4
// CHECK:STDOUT:   store i32 %b, ptr %b.addr, align 4
// CHECK:STDOUT:   store i32 %a, ptr %a.addr, align 4
// CHECK:STDOUT:   %0 = load i32, ptr %a.addr, align 4
// CHECK:STDOUT:   %1 = load i32, ptr %b.addr, align 4
// CHECK:STDOUT:   %add = add i32 %0, %1
// CHECK:STDOUT:   ret i32 %add
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: declare dllimport i32 @ExternalValue() #3
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: mustprogress nounwind uwtable
// CHECK:STDOUT: define linkonce_odr dso_local void @"??1?$Box@H@@QEAA@XZ"(ptr noundef nonnull align 4 dead_on_return(4) dereferenceable(4) %this) unnamed_addr #2 comdat align 2 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %this.addr = alloca ptr, align 8
// CHECK:STDOUT:   store ptr %this, ptr %this.addr, align 8
// CHECK:STDOUT:   %this1 = load ptr, ptr %this.addr, align 8
// CHECK:STDOUT:   %value = getelementptr inbounds nuw %struct.Box, ptr %this1, i32 0, i32 0
// CHECK:STDOUT:   store i32 0, ptr %value, align 4
// CHECK:STDOUT:   ret void
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
// CHECK:STDOUT: declare void @llvm.lifetime.start.p0(ptr captures(none)) #4
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define linkonce_odr void @_CSelfDestruct.Core.b30d8cf54a857e54(ptr %t) #0 comdat !dbg !50 {
// CHECK:STDOUT:   call void @"??1?$Box@H@@QEAA@XZ"(ptr %t), !dbg !54
// CHECK:STDOUT:   ret void, !dbg !55
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: mustprogress nounwind uwtable
// CHECK:STDOUT: define linkonce_odr dso_local noundef ptr @"??0?$Box@H@@QEAA@H@Z"(ptr noundef nonnull returned align 4 dereferenceable(4) %this, i32 noundef %v) unnamed_addr #2 comdat align 2 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %v.addr = alloca i32, align 4
// CHECK:STDOUT:   %this.addr = alloca ptr, align 8
// CHECK:STDOUT:   store i32 %v, ptr %v.addr, align 4
// CHECK:STDOUT:   store ptr %this, ptr %this.addr, align 8
// CHECK:STDOUT:   %this1 = load ptr, ptr %this.addr, align 8
// CHECK:STDOUT:   %value = getelementptr inbounds nuw %struct.Box, ptr %this1, i32 0, i32 0
// CHECK:STDOUT:   %0 = load i32, ptr %v.addr, align 4
// CHECK:STDOUT:   store i32 %0, ptr %value, align 4
// CHECK:STDOUT:   ret ptr %this1
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: mustprogress nounwind uwtable
// CHECK:STDOUT: define linkonce_odr dso_local noundef i32 @"?get@?$Box@H@@QEBAHXZ"(ptr noundef nonnull align 4 dereferenceable(4) %this) #2 comdat align 2 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %this.addr = alloca ptr, align 8
// CHECK:STDOUT:   store ptr %this, ptr %this.addr, align 8
// CHECK:STDOUT:   %this1 = load ptr, ptr %this.addr, align 8
// CHECK:STDOUT:   %value = getelementptr inbounds nuw %struct.Box, ptr %this1, i32 0, i32 0
// CHECK:STDOUT:   %0 = load i32, ptr %value, align 4
// CHECK:STDOUT:   ret i32 %0
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; uselistorder directives
// CHECK:STDOUT: uselistorder ptr @"??$Add@H@@YAHHH@Z", { 1, 0 }
// CHECK:STDOUT:
// CHECK:STDOUT: attributes #0 = { nounwind }
// CHECK:STDOUT: attributes #1 = { alwaysinline mustprogress uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
// CHECK:STDOUT: attributes #2 = { mustprogress nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
// CHECK:STDOUT: attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
// CHECK:STDOUT: attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
// CHECK:STDOUT:
// CHECK:STDOUT: !llvm.dbg.cu = !{!1, !23}
// CHECK:STDOUT: !llvm.linker.options = !{!2, !3}
// CHECK:STDOUT: !llvm.module.flags = !{!7, !59, !60, !61, !6}
// CHECK:STDOUT:
// CHECK:STDOUT: !0 = !DIFile(filename: "<carbon Cpp imports>", directory: "")
// CHECK:STDOUT: !1 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus_14, file: !0, isOptimized: true, runtimeVersion: 0, emissionKind: NoDebug, splitDebugInlining: false, nameTableKind: None)
// CHECK:STDOUT: !2 = !{!"/DEFAULTLIB:msvcrt.lib"}
// CHECK:STDOUT: !3 = !{!"/DEFAULTLIB:oldnames.lib"}
// CHECK:STDOUT: !6 = !{i32 2, !"CodeView", i32 1}
// CHECK:STDOUT: !7 = !{i32 2, !"Debug Info Version", i32 3}
// CHECK:STDOUT: !14 = !DIFile(filename: "min_prelude/parts/destroy.carbon", directory: "")
// CHECK:STDOUT: !22 = !DIFile(filename: "use_msvc_template.carbon", directory: "")
// CHECK:STDOUT: !23 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus, file: !22, producer: "carbon", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug)
// CHECK:STDOUT: !24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
// CHECK:STDOUT: !25 = !{!24}
// CHECK:STDOUT: !26 = !DISubroutineType(types: !25)
// CHECK:STDOUT: !27 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
// CHECK:STDOUT: !36 = !{null, !27}
// CHECK:STDOUT: !37 = !DISubroutineType(types: !36)
// CHECK:STDOUT: !38 = distinct !DISubprogram(name: "Run", linkageName: "main", scope: null, file: !22, line: 14, type: !26, spFlags: DISPFlagDefinition, unit: !23)
// CHECK:STDOUT: !41 = !DILocation(line: 15, column: 3, scope: !38)
// CHECK:STDOUT: !42 = !DILocation(line: 15, column: 25, scope: !38)
// CHECK:STDOUT: !44 = !DILocation(line: 16, column: 26, scope: !38)
// CHECK:STDOUT: !45 = !DILocation(line: 16, column: 35, scope: !38)
// CHECK:STDOUT: !46 = !DILocation(line: 16, column: 18, scope: !38)
// CHECK:STDOUT: !47 = !DILocation(line: 16, column: 52, scope: !38)
// CHECK:STDOUT: !48 = !DILocation(line: 16, column: 10, scope: !38)
// CHECK:STDOUT: !49 = !DILocation(line: 16, column: 3, scope: !38)
// CHECK:STDOUT: !50 = distinct !DISubprogram(name: "SelfDestruct", linkageName: "_CSelfDestruct.Core.b30d8cf54a857e54", scope: null, file: !14, line: 32, type: !37, spFlags: DISPFlagDefinition, unit: !23, retainedNodes: !56)
// CHECK:STDOUT: !51 = !DILocalVariable(arg: 1, scope: !50, type: !27)
// CHECK:STDOUT: !54 = !DILocation(line: 34, column: 5, scope: !50)
// CHECK:STDOUT: !55 = !DILocation(line: 32, column: 1, scope: !50)
// CHECK:STDOUT: !56 = !{!51}
// CHECK:STDOUT: !57 = !{}
// CHECK:STDOUT: !58 = !{i64 4}
// CHECK:STDOUT: !59 = !{i32 8, !"PIC Level", i32 2}
// CHECK:STDOUT: !60 = !{i32 7, !"uwtable", i32 2}
// CHECK:STDOUT: !61 = !{i32 1, !"MaxTLSAlign", i32 65536}
// CHECK:STDOUT:
