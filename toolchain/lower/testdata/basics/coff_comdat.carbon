// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
// INCLUDE-FILE: toolchain/testing/testdata/min_prelude/int.carbon
// EXTRA-ARGS: --target=x86_64-pc-windows-msvc
//
// AUTOUPDATE
// TIP: To test this file alone, run:
// TIP:   bazel test //toolchain/testing:file_test --test_arg=--file_tests=toolchain/lower/testdata/basics/coff_comdat.carbon
// TIP: To dump output, run:
// TIP:   bazel run //toolchain/testing:file_test -- --dump_output --file_tests=toolchain/lower/testdata/basics/coff_comdat.carbon

// Verify COFF targets attach COMDAT groups to weak_odr (generated/thunk) and
// linkonce_odr (specific) definitions, without attaching them to strong or
// internal definitions or leaving orphaned COMDATs after specific coalescing.

class C { var x: i32; }
class D { var x: i32; }

var g: i32 = 1;

fn Generic[T: type](_: T) {}

fn Call() {
  var local_c: C = {.x = 1};
  var local_d: D = {.x = 2};
  Generic(local_c);
  Generic(local_d);
  Generic(g);
}

// CHECK:STDOUT: ; ---
// CHECK:STDOUT: ; ModuleID = 'coff_comdat.carbon'
// CHECK:STDOUT: source_filename = "coff_comdat.carbon"
// CHECK:STDOUT:
// CHECK:STDOUT: $"_COp.991ec6fea7332ad5:core.SubobjectDestroy.Core" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $"_COp.a50fd899f969e609:core.SubobjectDestroy.Core" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $"_COp.08d9e38b928ba575:core.SubobjectDestroy.Core" = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $_CGeneric.Main.9522ff908e97e267 = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $_CGeneric.Main.55456748a8a2eb70 = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $_CSelfDestruct.Core.0ee92c77788c7639 = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $_CSelfDestruct.Core.356af3b6aef18564 = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: $_CSelfDestruct.Core.f127f30143696d51 = comdat any
// CHECK:STDOUT:
// CHECK:STDOUT: @_Cg.Main = global i32 0
// CHECK:STDOUT: @C.val.loc26_3.1 = internal constant { i32 } { i32 1 }
// CHECK:STDOUT: @D.val.loc27_3.1 = internal constant { i32 } { i32 2 }
// CHECK:STDOUT: @llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 0, ptr @_C__global_init.Main, ptr null }]
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define void @_CCall.Main() #0 !dbg !26 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %local_c.var = alloca { i32 }, align 4, !dbg !27
// CHECK:STDOUT:   %local_d.var = alloca { i32 }, align 4, !dbg !30
// CHECK:STDOUT:   call void @llvm.lifetime.start.p0(ptr %local_c.var), !dbg !27
// CHECK:STDOUT:   %.loc26_27.3.x = getelementptr inbounds nuw i8, ptr %local_c.var, i64 0, !dbg !28
// CHECK:STDOUT:   call void @llvm.memcpy.p0.p0.i64(ptr align 4 %local_c.var, ptr align 4 @C.val.loc26_3.1, i64 4, i1 false), !dbg !27
// CHECK:STDOUT:   call void @llvm.lifetime.start.p0(ptr %local_d.var), !dbg !30
// CHECK:STDOUT:   %.loc27_27.3.x = getelementptr inbounds nuw i8, ptr %local_d.var, i64 0, !dbg !31
// CHECK:STDOUT:   call void @llvm.memcpy.p0.p0.i64(ptr align 4 %local_d.var, ptr align 4 @D.val.loc27_3.1, i64 4, i1 false), !dbg !30
// CHECK:STDOUT:   call void @_CGeneric.Main.9522ff908e97e267(ptr %local_c.var), !dbg !34
// CHECK:STDOUT:   call void @_CGeneric.Main.9522ff908e97e267(ptr %local_d.var), !dbg !36
// CHECK:STDOUT:   %.loc30 = load i32, ptr @_Cg.Main, align 4, !dbg !37
// CHECK:STDOUT:   call void @_CGeneric.Main.55456748a8a2eb70(i32 %.loc30), !dbg !38
// CHECK:STDOUT:   call void @_CSelfDestruct.Core.0ee92c77788c7639(ptr %local_d.var), !dbg !30
// CHECK:STDOUT:   call void @_CSelfDestruct.Core.356af3b6aef18564(ptr %local_c.var), !dbg !27
// CHECK:STDOUT:   ret void, !dbg !41
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define weak_odr void @"_COp.991ec6fea7332ad5:core.SubobjectDestroy.Core"(ptr %self) #0 comdat !dbg !42 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %.loc27_3.1.x = getelementptr inbounds nuw i8, ptr %self, i64 0, !dbg !44
// CHECK:STDOUT:   call void @_CSelfDestruct.Core.f127f30143696d51(ptr %.loc27_3.1.x), !dbg !44
// CHECK:STDOUT:   ret void, !dbg !44
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define weak_odr void @"_COp.a50fd899f969e609:core.SubobjectDestroy.Core"(ptr %self) #0 comdat !dbg !46 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %.loc27_3.1.x = getelementptr inbounds nuw i8, ptr %self, i64 0, !dbg !48
// CHECK:STDOUT:   call void @_CSelfDestruct.Core.f127f30143696d51(ptr %.loc27_3.1.x), !dbg !48
// CHECK:STDOUT:   ret void, !dbg !48
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define weak_odr void @"_COp.08d9e38b928ba575:core.SubobjectDestroy.Core"(ptr %self) #0 comdat !dbg !50 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   %.loc26_3.1.x = getelementptr inbounds nuw i8, ptr %self, i64 0, !dbg !52
// CHECK:STDOUT:   call void @_CSelfDestruct.Core.f127f30143696d51(ptr %.loc26_3.1.x), !dbg !52
// CHECK:STDOUT:   ret void, !dbg !52
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
// CHECK:STDOUT: declare void @llvm.lifetime.start.p0(ptr captures(none)) #1
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
// CHECK:STDOUT: declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define linkonce_odr void @_CGeneric.Main.9522ff908e97e267(ptr %_) #0 comdat !dbg !57 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   ret void, !dbg !60
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define linkonce_odr void @_CGeneric.Main.55456748a8a2eb70(i32 %_) #0 comdat !dbg !67 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   ret void, !dbg !70
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define linkonce_odr void @_CSelfDestruct.Core.0ee92c77788c7639(ptr %t) #0 comdat !dbg !72 {
// CHECK:STDOUT:   call void @"_COp.a50fd899f969e609:core.SubobjectDestroy.Core"(ptr %t), !dbg !76
// CHECK:STDOUT:   ret void, !dbg !77
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define linkonce_odr void @_CSelfDestruct.Core.356af3b6aef18564(ptr %t) #0 comdat !dbg !79 {
// CHECK:STDOUT:   call void @"_COp.08d9e38b928ba575:core.SubobjectDestroy.Core"(ptr %t), !dbg !83
// CHECK:STDOUT:   ret void, !dbg !84
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define linkonce_odr void @_CSelfDestruct.Core.f127f30143696d51(ptr %t) #0 comdat !dbg !86 {
// CHECK:STDOUT:   ret void, !dbg !91
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; Function Attrs: nounwind
// CHECK:STDOUT: define internal void @_C__global_init.Main() #0 !dbg !54 {
// CHECK:STDOUT: entry:
// CHECK:STDOUT:   store i32 1, ptr @_Cg.Main, align 4, !dbg !55
// CHECK:STDOUT:   ret void, !dbg !56
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: ; uselistorder directives
// CHECK:STDOUT: uselistorder ptr @llvm.lifetime.start.p0, { 1, 0 }
// CHECK:STDOUT: uselistorder ptr @llvm.memcpy.p0.p0.i64, { 1, 0 }
// CHECK:STDOUT: uselistorder ptr @_CGeneric.Main.9522ff908e97e267, { 1, 0 }
// CHECK:STDOUT: uselistorder ptr @_CSelfDestruct.Core.f127f30143696d51, { 2, 1, 0 }
// CHECK:STDOUT:
// CHECK:STDOUT: attributes #0 = { nounwind }
// CHECK:STDOUT: attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
// CHECK:STDOUT:
// CHECK:STDOUT: !llvm.dbg.cu = !{!19}
// CHECK:STDOUT: !llvm.module.flags = !{!2, !3}
// CHECK:STDOUT:
// CHECK:STDOUT: !2 = !{i32 2, !"CodeView", i32 1}
// CHECK:STDOUT: !3 = !{i32 2, !"Debug Info Version", i32 3}
// CHECK:STDOUT: !10 = !DIFile(filename: "min_prelude/parts/destroy.carbon", directory: "")
// CHECK:STDOUT: !18 = !DIFile(filename: "coff_comdat.carbon", directory: "")
// CHECK:STDOUT: !19 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus, file: !18, producer: "carbon", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug)
// CHECK:STDOUT: !20 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
// CHECK:STDOUT: !21 = !{null}
// CHECK:STDOUT: !22 = !DISubroutineType(types: !21)
// CHECK:STDOUT: !23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
// CHECK:STDOUT: !24 = !{null, !23}
// CHECK:STDOUT: !25 = !DISubroutineType(types: !24)
// CHECK:STDOUT: !26 = distinct !DISubprogram(name: "Call", linkageName: "_CCall.Main", scope: null, file: !18, line: 25, type: !22, spFlags: DISPFlagDefinition, unit: !19)
// CHECK:STDOUT: !27 = !DILocation(line: 26, column: 3, scope: !26)
// CHECK:STDOUT: !28 = !DILocation(line: 26, column: 20, scope: !26)
// CHECK:STDOUT: !30 = !DILocation(line: 27, column: 3, scope: !26)
// CHECK:STDOUT: !31 = !DILocation(line: 27, column: 20, scope: !26)
// CHECK:STDOUT: !34 = !DILocation(line: 28, column: 3, scope: !26)
// CHECK:STDOUT: !36 = !DILocation(line: 29, column: 3, scope: !26)
// CHECK:STDOUT: !37 = !DILocation(line: 30, column: 11, scope: !26)
// CHECK:STDOUT: !38 = !DILocation(line: 30, column: 3, scope: !26)
// CHECK:STDOUT: !39 = !{null, !20}
// CHECK:STDOUT: !40 = !DISubroutineType(types: !39)
// CHECK:STDOUT: !41 = !DILocation(line: 25, column: 1, scope: !26)
// CHECK:STDOUT: !42 = distinct !DISubprogram(name: "Op", linkageName: "_COp.991ec6fea7332ad5:core.SubobjectDestroy.Core", scope: null, file: !18, line: 27, type: !25, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !45)
// CHECK:STDOUT: !43 = !DILocalVariable(arg: 1, scope: !42, type: !23)
// CHECK:STDOUT: !44 = !DILocation(line: 27, column: 3, scope: !42)
// CHECK:STDOUT: !45 = !{!43}
// CHECK:STDOUT: !46 = distinct !DISubprogram(name: "Op", linkageName: "_COp.a50fd899f969e609:core.SubobjectDestroy.Core", scope: null, file: !18, line: 27, type: !25, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !49)
// CHECK:STDOUT: !47 = !DILocalVariable(arg: 1, scope: !46, type: !23)
// CHECK:STDOUT: !48 = !DILocation(line: 27, column: 3, scope: !46)
// CHECK:STDOUT: !49 = !{!47}
// CHECK:STDOUT: !50 = distinct !DISubprogram(name: "Op", linkageName: "_COp.08d9e38b928ba575:core.SubobjectDestroy.Core", scope: null, file: !18, line: 26, type: !25, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !53)
// CHECK:STDOUT: !51 = !DILocalVariable(arg: 1, scope: !50, type: !23)
// CHECK:STDOUT: !52 = !DILocation(line: 26, column: 3, scope: !50)
// CHECK:STDOUT: !53 = !{!51}
// CHECK:STDOUT: !54 = distinct !DISubprogram(name: "__global_init", linkageName: "_C__global_init.Main", scope: null, file: !18, type: !22, spFlags: DISPFlagDefinition, unit: !19)
// CHECK:STDOUT: !55 = !DILocation(line: 21, column: 1, scope: !54)
// CHECK:STDOUT: !56 = !DILocation(line: 0, scope: !54)
// CHECK:STDOUT: !57 = distinct !DISubprogram(name: "Generic", linkageName: "_CGeneric.Main.9522ff908e97e267", scope: null, file: !18, line: 23, type: !25, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !61)
// CHECK:STDOUT: !58 = !DILocalVariable(arg: 1, scope: !57, type: !23)
// CHECK:STDOUT: !60 = !DILocation(line: 23, column: 1, scope: !57)
// CHECK:STDOUT: !61 = !{!58}
// CHECK:STDOUT: !67 = distinct !DISubprogram(name: "Generic", linkageName: "_CGeneric.Main.55456748a8a2eb70", scope: null, file: !18, line: 23, type: !40, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !71)
// CHECK:STDOUT: !68 = !DILocalVariable(arg: 1, scope: !67, type: !20)
// CHECK:STDOUT: !70 = !DILocation(line: 23, column: 1, scope: !67)
// CHECK:STDOUT: !71 = !{!68}
// CHECK:STDOUT: !72 = distinct !DISubprogram(name: "SelfDestruct", linkageName: "_CSelfDestruct.Core.0ee92c77788c7639", scope: null, file: !10, line: 32, type: !25, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !78)
// CHECK:STDOUT: !73 = !DILocalVariable(arg: 1, scope: !72, type: !23)
// CHECK:STDOUT: !76 = !DILocation(line: 34, column: 5, scope: !72)
// CHECK:STDOUT: !77 = !DILocation(line: 32, column: 1, scope: !72)
// CHECK:STDOUT: !78 = !{!73}
// CHECK:STDOUT: !79 = distinct !DISubprogram(name: "SelfDestruct", linkageName: "_CSelfDestruct.Core.356af3b6aef18564", scope: null, file: !10, line: 32, type: !25, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !85)
// CHECK:STDOUT: !80 = !DILocalVariable(arg: 1, scope: !79, type: !23)
// CHECK:STDOUT: !83 = !DILocation(line: 34, column: 5, scope: !79)
// CHECK:STDOUT: !84 = !DILocation(line: 32, column: 1, scope: !79)
// CHECK:STDOUT: !85 = !{!80}
// CHECK:STDOUT: !86 = distinct !DISubprogram(name: "SelfDestruct", linkageName: "_CSelfDestruct.Core.f127f30143696d51", scope: null, file: !10, line: 32, type: !40, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !92)
// CHECK:STDOUT: !87 = !DILocalVariable(arg: 1, scope: !86, type: !20)
// CHECK:STDOUT: !91 = !DILocation(line: 32, column: 1, scope: !86)
// CHECK:STDOUT: !92 = !{!87}
// CHECK:STDOUT:
