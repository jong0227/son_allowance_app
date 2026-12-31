/// 지도 파일에 든 놀이 목록. 부모에게 얼마나 했는지 보여 줄 때 쓴다.
/// 놀이를 더하면 여기에도 한 줄을 더한다(`playgrounds_test`가 지도 파일과 견준다).
enum PlaySubject {
  math('수학', [
    ('birthday', '생일이 겹칠 확률', 9),
    ('nines', '0.999…는 정말 1일까?', 8),
    ('monty', '문 두 개, 정말 반반일까?', 7),
    ('calculus', '미분과 적분은 왜 정반대일까?', 7),
    ('radian', '한 바퀴는 왜 360도일까?', 8),
    ('fourier', '섞인 소리를 어떻게 도로 나눌까?', 8),
    ('spin', '동그라미만 돌려 꽃을 그릴 수 있을까?', 8),
  ]),
  science('과학', [
    ('ai', 'AI는 어떻게 다음 말을 맞힐까?', 7),
    ('chip', '빛으로 얼마나 가늘게 그릴까?', 7),
    ('infinity', '무한에도 크기가 있을까?', 6),
    ('atom119', '119번 원소는 왜 아직 없을까?', 8),
    ('cloud', '진짜 원자는 어떻게 생겼을까?', 8),
    ('dimension', '4차원 손님이 찾아오면 어떻게 보일까?', 8),
  ]),
  economy('경제', [
    ('price', '가격은 누가 정할까?', 5),
    ('deals', '진짜 싼 건 어느 쪽?', 4),
    ('gacha', '뽑기, 몇 번이면 나올까?', 4),
    ('infl', '돈을 많이 찍으면 부자가 될까?', 4),
    ('trade', '왜 서로 바꿀까?', 5),
    ('risk', '달걀을 나눠 담으면?', 5),
  ]);

  const PlaySubject(this.label, this.games);
  final String label;

  /// (id, 제목, 장면 수)
  final List<(String, String, int)> games;
}
