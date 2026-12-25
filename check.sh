#!/bin/zsh
# サポート・プライバシーのページ(index.html)に、要ることが書いてあるかを確かめる。日本語と英語の両方
#   使い方: zsh check.sh
cd "${0:A:h}"
F=index.html; ng=0
[ -f $F ] || { print "check: FAIL(index.html がない)"; exit 1; }
need() { grep -qF -- "$1" $F || { print "NG: 「$1」がない"; ng=1; }; }
line() { grep -F -- "$1" $F | grep -F -- "$2" | grep -qF -- "$3" || { print "NG: 「$1」の行に「$2」「$3」がない"; ng=1; }; }
for i in 'id="privacy"' 'id="support"' 'id="contact"' 'id="en"' 'appkaoritateda@gmail.com' 'icon.png'; do need "$i"; done
# Apple へ送るもの3つ
for i in 再生の地図 画像で共有 出発と到着 'replay map' 'Share as image' 'start and end'; do need "$i"; done
# 「座標を隠す」で止まるもの(地名の表示・地図の写真)と止まらないもの(再生の地図)
line 座標を隠す 地図の写真 再生の地図
line 'Hide coordinates' 'map picture' 'replay map'
# 「座標を隠す」は再生の地図を隠さないので、「場所が分からない」とまでは言わない
grep -F 座標を隠す $F | grep -qF 場所が分からない && { print "NG: 座標を隠すの効き目を言いすぎ"; ng=1; }
grep -F 'Hide coordinates' $F | grep -qF 'keeps your location out' && { print "NG: Hide coordinates を言いすぎ"; ng=1; }
# 値段の決まり
for i in 30分 1台に1回 買い切り 購入を復元 '30 minutes' 'once per device' 'one-time purchase' 'Restore Purchase'; do need "$i"; done
# 復元は設定画面からもできる(1.0.1 から)
for i in 'アプリの「設定」にある「購入を復元」' '“Restore Purchase” in the app’s Settings'; do need "$i"; done
# 警告は目安
for i in 目安 '安全を保証' 'guide only' 'not guarantee'; do need "$i"; done
# Mac では配らない(2026-12-19 舘田さん決定)ので、Mac で使える話を書かない
grep -q 'Mac' $F && { print "NG: Mac の話が残っている"; ng=1; }
[ $ng = 0 ] && print "check: PASS" || { print "check: FAIL"; exit 1; }
