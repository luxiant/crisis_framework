#!/usr/bin/env python3
"""공유 작성 블록을 세션 지시의 작업 파일에서 CLAUDE.md 로 옮기고 그 해시를 값 정본에 심는 결정 세션의 설비.

**이 모듈은 검증 스크립트가 부르지 않는다.** 블록의 정본이 세션 지시이고 세션 지시가 리포 밖에 살므로, 결정
세션이 그 작업 파일의 경로를 인자로 주어 이 모듈을 부른다. CI 에서 CLAUDE.md 의 블록을 값 정본과 맞대는 자리는
원장 검증기의 검사 79 이며, 블록의 경계는 그 검사와 이 설비가 함께 부르는 `wiki_common.writing_block` 이 든다.

쓰는 꼴은 아래와 같다.

    python3 -I scripts/writingblock.py carry <세션 지시> <CLAUDE.md> <값 정본>
        세션 지시의 블록을 CLAUDE.md 의 두 표지 사이에 바이트 그대로 옮기고 그 sha256 을 값 정본의
        WRITINGHASH 블록에 심는다. 옮긴 뒤에 세 자리의 해시가 같음을 단언한다.
    python3 -I scripts/writingblock.py compare <세션 지시> <값 정본>
        세션 지시의 블록의 sha256 이 값 정본의 값과 같은지를 잰다. 다르면 비영으로 끝난다.
    python3 -I scripts/writingblock.py selftest
        임시 파일에 어긋남을 주입하는 음성 대조를 돈다.

부피는 바이트로 재고 글자 수로 재지 않는다.
"""
import hashlib
import re
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from wiki_common import WRITINGHASH_BLOCK, WRITINGHASH_LINE, writing_block  # noqa: E402

BEGIN = "<!-- BEGIN WRITINGRULES -->\n"
END = "<!-- END WRITINGRULES -->"


def block_of(path: Path) -> bytes:
    data, why = writing_block(path.read_text(encoding="utf-8"))
    if data is None:
        raise SystemExit(f"{path} 의 공유 작성 블록을 읽을 수 없다: {why}")
    return data


def hash_in(baseline: Path) -> str:
    m = WRITINGHASH_BLOCK.search(baseline.read_text(encoding="utf-8"))
    vals = WRITINGHASH_LINE.findall(m.group(1)) if m else []
    if len(vals) != 1:
        raise SystemExit(f"{baseline} 의 WRITINGHASH 블록이 해시 줄을 하나로 들지 않는다 ({len(vals)})")
    return vals[0]


def carry(si: Path, claude: Path, baseline: Path) -> str:
    data = block_of(si)
    digest = hashlib.sha256(data).hexdigest()
    # CLAUDE.md 의 두 표지 사이를 갈아 끼운다. 표지가 하나씩 서는지는 block_of 가 먼저 단언한다.
    block_of(claude)
    t = claude.read_text(encoding="utf-8")
    b = t.index(BEGIN) + len(BEGIN)
    e = re.search(r"^" + re.escape(END) + r"$", t, re.M).start()
    claude.write_text(t[:b] + data.decode("utf-8") + t[e:], encoding="utf-8")
    hash_in(baseline)
    bt = baseline.read_text(encoding="utf-8")
    new, n = re.subn(r"^WRITINGHASH_SHA256=[0-9a-f]{64}$", "WRITINGHASH_SHA256=" + digest, bt, flags=re.M)
    if n != 1:
        raise SystemExit("값 정본의 해시 줄이 하나로 서지 않는다")
    baseline.write_text(new, encoding="utf-8")
    # 옮긴 뒤의 세 자리를 다시 읽어 맞댄다. 쓰기가 줄끝이나 말미를 바꾸면 여기서 터진다.
    got = {hashlib.sha256(block_of(si)).hexdigest(), hashlib.sha256(block_of(claude)).hexdigest(),
           hash_in(baseline)}
    if got != {digest}:
        raise SystemExit(f"옮긴 뒤 세 자리의 해시가 갈린다: {sorted(got)}")
    return digest


def compare(si: Path, baseline: Path) -> int:
    data = block_of(si)
    got, want = hashlib.sha256(data).hexdigest(), hash_in(baseline)
    print(f"블록 {len(data)} 바이트 · 해시 {got[:12]} · 값 정본 {want[:12]} · {'같다' if got == want else '다르다'}")
    return 0 if got == want else 1


def selftest() -> int:
    ok = True
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        si, cl, bl = d / "si.md", d / "CLAUDE.md", d / "baseline.md"
        si.write_text("# S\n\n" + BEGIN + "rule one\n\nrule two\n" + END + "\n\ntail\n", encoding="utf-8")
        cl.write_text("# C\n\n" + BEGIN + "old\n" + END + "\n", encoding="utf-8")
        bl.write_text("<!-- WRITINGHASH:BEGIN -->\nWRITINGHASH_SHA256=" + "0" * 64
                      + "\n<!-- WRITINGHASH:END -->\n", encoding="utf-8")
        digest = carry(si, cl, bl)
        ok &= compare(si, bl) == 0
        ok &= block_of(cl) == b"rule one\n\nrule two\n"
        print("carry 뒤 세 자리의 같음", "OK" if ok else "FAIL")
        # 주입: 세션 지시의 블록 안에서 낱말 하나를 바꾸면 compare 가 다르다고 내야 한다.
        si.write_text(si.read_text(encoding="utf-8").replace("rule two", "rule 2"), encoding="utf-8")
        hit = compare(si, bl) == 1
        print("블록 안의 변경을 잡는가", "OK" if hit else "FAIL")
        ok &= hit
        # 주입: 표지가 둘 서면 읽기가 터져야 한다.
        cl.write_text(cl.read_text(encoding="utf-8") + BEGIN, encoding="utf-8")
        try:
            block_of(cl)
            print("겹친 표지를 잡는가 FAIL")
            ok = False
        except SystemExit:
            print("겹친 표지를 잡는가 OK")
        # 대조군: 블록 밖의 줄을 바꾸어도 해시가 그대로여야 한다.
        si.write_text(si.read_text(encoding="utf-8").replace("rule 2", "rule two").replace("tail", "other"),
                      encoding="utf-8")
        same = hashlib.sha256(block_of(si)).hexdigest() == digest
        print("블록 밖의 변경을 무시하는가", "OK" if same else "FAIL")
        ok &= same
    return 0 if ok else 1


def main(argv: list[str]) -> int:
    if len(argv) >= 2 and argv[1] == "carry" and len(argv) == 5:
        print(carry(Path(argv[2]), Path(argv[3]), Path(argv[4])))
        return 0
    if len(argv) >= 2 and argv[1] == "compare" and len(argv) == 4:
        return compare(Path(argv[2]), Path(argv[3]))
    if len(argv) == 2 and argv[1] == "selftest":
        return selftest()
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
