// ViewModel 단위 테스트 — 화면 없이 상태가 어떻게 바뀌는지만 본다.
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/models.dart';
import 'package:swatch_v2/viewmodels/board_view_model.dart';
import 'package:swatch_v2/viewmodels/reference_view_model.dart';

import 'fakes.dart';

void main() {
  test('load: 성공하면 목록, 실패하면 error', () async {
    final ok = ReferenceViewModel(FakeReferenceRepository(seed: sampleReferences));
    await ok.load();
    expect(ok.items.length, 2);
    expect(ok.error, isNull);

    final bad = ReferenceViewModel(FakeReferenceRepository(fail: true));
    await bad.load();
    expect(bad.error, isNotNull);
    expect(bad.loading, isFalse);
  });

  test('selectTag: 서버에 다시 묻지 않고 거른다', () async {
    final repo = FakeReferenceRepository(seed: sampleReferences);
    final vm = ReferenceViewModel(repo);
    await vm.load();
    vm.selectTag('로고');
    expect(vm.items.single.title, '산 모양 로고');
    expect(repo.calls, 1);
  });

  test('moveToBoard: PATCH 후 보드별 개수가 바로 바뀐다', () async {
    final vm = ReferenceViewModel(FakeReferenceRepository(seed: sampleReferences));
    await vm.load();
    expect(vm.countInBoard('b1'), 2);

    await vm.moveToBoard(['r2'], 'b2');
    expect(vm.countInBoard('b1'), 1);
    expect(vm.inBoard('b2').single.id, 'r2');
  });

  test('save: POST 후 맨 앞에 들어간다', () async {
    final vm = ReferenceViewModel(FakeReferenceRepository(seed: sampleReferences));
    await vm.load();
    await vm.save(const Reference(
      id: '',
      title: '새 레퍼런스',
      source: '직접 추가',
      imageUrl: '',
      types: [],
      reason: '여백을 과감히 비운 점이 좋다',
      tags: [],
      boardId: 'b1',
      savedAt: '2026-12-16',
    ));
    expect(vm.items.first.title, '새 레퍼런스');
    expect(vm.items.first.id, isNotEmpty);
  });

  test('BoardViewModel: 새 보드가 목록 끝에 붙는다', () async {
    final vm = BoardViewModel(FakeBoardRepository());
    await vm.load();
    final before = vm.boards.length;
    await vm.createBoard('졸업 작품', '');
    expect(vm.boards.length, before + 1);
    expect(vm.boards.last.name, '졸업 작품');
  });
}
