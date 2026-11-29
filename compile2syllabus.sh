#!/usr/bin/bash
set -euo pipefail
## --push を付けたときだけ git commit / push する（既定はコンパイルのみ）
DO_PUSH=0
if [ $# -gt 0 ]; then
  for arg in "$@"; do
    if [ "$arg" = "--push" ]; then DO_PUSH=1; fi
  done
fi
#####################################################################syl 2
## changePath
path="Psychometrics/v1_2/syllabus2/tex"
filename="syllabus2a"
cd "$path" || { echo "ディレクトリが見つかりません: $path" >&2; exit 1; }

## backup
cp ${filename}.tex ${filename}.old
########### upgrade patch
val=$(sed -n 4p ${filename}.tex )
version=`echo $val | sed -E "s/lhead{version.//" | sed -E "s/}//"`
version=${version#\\}

if [[ ${version} =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
  all=${BASH_REMATCH[0]}
  major=${BASH_REMATCH[1]}
  minor=${BASH_REMATCH[2]}
  patch=${BASH_REMATCH[3]}
fi

plusOne=`expr "$patch" "+" "1"`
newVer=${major}.${minor}.${plusOne}
newval=`echo $val | sed -e "s/$version/$newVer/"`
#echo $val | sed -e "s/$val/$newval/"
echo "New version"$newVer
echo "応用シラバス2A，現在のバージョンは次の通りです。"
cat ${filename}.tex
echo "かきかえます"
## 2026-11-29: 原本を先に消す書き方(cat | (rm; sed >))は，混んでいると読み込む前に消えて原本が空になる(実際に起きた)。一時ファイルに書いて空でないことを確かめてから差し替える
sed "s/$val/$newval/" ${filename}.tex > ${filename}.tex.tmp
if [ -s ${filename}.tex.tmp ] && [ "$(wc -l < ${filename}.tex.tmp)" -eq "$(wc -l < ${filename}.tex)" ]; then
  mv ${filename}.tex.tmp ${filename}.tex
else
  rm -f ${filename}.tex.tmp
  echo "版数の書き換えに失敗しました。原本(${filename}.tex)はそのままです" >&2
  exit 1
fi
echo "かきかえました"
cat ${filename}.tex
echo "コンパイルを始めます"
cp ${filename}.tex tmp.tex

echo "応用シラバス2Aの最新バージョンは"$newVer "です。" >| ../../Syllabus_versions2a.md

## LateX Main
rm -f error.log
lualatex -interaction=nonstopmode tmp || true
biber tmp || true
lualatex -interaction=nonstopmode tmp || true
lualatex -interaction=nonstopmode tmp || true
upmendex -r -c -g -s ../../../../indexStyle.ist tmp || true
upmendex -r -c -g -s ../../../../indexStyle.ist ridx.idx -o ridx.ind > /dev/null 2>&1 || true
lualatex -interaction=nonstopmode tmp || true
## Tex Warning Check
grep 'undefined' tmp.log > error2a.log || true
grep 'multiply' tmp.log >> error2a.log || true
grep 'Citation' tmp.log >> error2a.log || true
grep 'Overfull' tmp.log >> error2a.log || true
## cleanup
mv tmp.pdf ../../${filename}.pdf
mv tmp.log ../../${filename}.log
rm -f tmp.*

################################################ 2B
filename="syllabus2b"
cd "$path" || { echo "ディレクトリが見つかりません: $path" >&2; exit 1; }
## backup
cp ${filename}.tex ${filename}.old
########### upgrade patch
val=$(sed -n 4p ${filename}.tex )
version=`echo $val | sed -E "s/lhead{version.//" | sed -E "s/}//"`
version=${version#\\}

if [[ ${version} =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
  all=${BASH_REMATCH[0]}
  major=${BASH_REMATCH[1]}
  minor=${BASH_REMATCH[2]}
  patch=${BASH_REMATCH[3]}
fi

plusOne=`expr "$patch" "+" "1"`
newVer=${major}.${minor}.${plusOne}
newval=`echo $val | sed -e "s/$version/$newVer/"`
#echo $val | sed -e "s/$val/$newval/"
echo "New version"$newVer
echo "応用シラバス2B，現在のバージョンは次の通りです。"
cat ${filename}.tex
echo "かきかえます"
## 2026-11-29: 原本を先に消す書き方(cat | (rm; sed >))は，混んでいると読み込む前に消えて原本が空になる(実際に起きた)。一時ファイルに書いて空でないことを確かめてから差し替える
sed "s/$val/$newval/" ${filename}.tex > ${filename}.tex.tmp
if [ -s ${filename}.tex.tmp ] && [ "$(wc -l < ${filename}.tex.tmp)" -eq "$(wc -l < ${filename}.tex)" ]; then
  mv ${filename}.tex.tmp ${filename}.tex
else
  rm -f ${filename}.tex.tmp
  echo "版数の書き換えに失敗しました。原本(${filename}.tex)はそのままです" >&2
  exit 1
fi
echo "かきかえました"
cat ${filename}.tex
echo "コンパイルを始めます"
cp ${filename}.tex tmp.tex

echo "応用シラバス2Bの最新バージョンは"$newVer "です。" >| ../../Syllabus_versions2b.md

## LateX Main
rm -f error.log
lualatex -interaction=nonstopmode tmp || true
biber tmp || true
lualatex -interaction=nonstopmode tmp || true
lualatex -interaction=nonstopmode tmp || true
upmendex -r -c -g -s ../../../../indexStyle.ist tmp || true
upmendex -r -c -g -s ../../../../indexStyle.ist ridx.idx -o ridx.ind > /dev/null 2>&1 || true
lualatex -interaction=nonstopmode tmp || true
## Tex Warning Check
grep 'undefined' tmp.log > error2b.log || true
grep 'multiply' tmp.log >> error2b.log || true
grep 'Citation' tmp.log >> error2b.log || true
grep 'Overfull' tmp.log >> error2b.log || true
## cleanup
mv tmp.pdf ../../${filename}.pdf
mv tmp.log ../../${filename}.log
rm -f tmp.*
## 中間ファイルの掃除（gitに入れない・作業ツリーに残さない）
rm -f *.aux *.dvi *.toc *.lot *.lof
rm -f *.bbl *.blg *.bcf *.run.xml
rm -f *.out *.fls *.fdb_latexmk *.synctex.gz
rm -f *.ltjruby *.ilg *.idx *.ind
## 章別コンパイルの副産物（本体のログは上で mv 済み）
rm -f ch*.log ch*.pdf m*.log b*.log
rm -f *.run.xml
rm -f *.bcf
cd ..

########################## Show Message
echo $(date)
echo 'データ解析応用のシラバスを改定しました。'
cat Syllabus_versions2a.md
cat Syllabus_versions2b.md
cat syllabus2/error2a.log
cat syllabus2/error2b.log


if [ "$DO_PUSH" -eq 1 ]; then
  today=$(LANG="ja_JP.UTF-8" date)
  git add --all
  git commit -m "$today"
  git push
else
  echo "コンパイルのみ実行しました。コミット・プッシュするには --push を付けてください。"
fi
