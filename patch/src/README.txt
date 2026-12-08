SteamWorld Dig 非公式日本語化パッチ
=====================================

PC 版「SteamWorld Dig」（Steam 版・Amazon Games 版）のテキストを日本語で表示するための非公式パッチです。
対応しているゲームのバージョン：Steam 版 v1.10b、Amazon Games 版 v1.10
翻訳はすべて新たに書き起こしたものです。

■ 内容
  このパッチにはゲームのファイルは含まれていません。
  日本語フォントは、お使いの PC にあるゲームのフォントを読み込み、
  そこへ日本語の文字（BIZ UDPゴシック）を書き足して、その場で生成します。

■ インストール
  1. この zip を好きな場所に展開します。
  2. install.bat をダブルクリックします。
     Steam 版・Amazon Games 版のインストール先は自動で探します。
     両方入っている場合は、どちらに適用するか番号で選んでください。見つからない場合は、
     ゲームのフォルダ（SteamWorldDig.exe があるフォルダ）を install.bat にドラッグ＆ドロップしてください。
  3. 「日本語化が完了しました」と表示されたら、ゲームを起動してください。

  ※ ゲームを一度も起動していない場合でも動作しますが、うまくいかないときは
     一度ゲームを起動・終了してから install.bat を実行し直してください。

■ アンインストール
  uninstall.bat をダブルクリックすると、元のフォントに戻し、言語設定を元に戻します。
  （ゲームのフォルダを uninstall.bat にドラッグ＆ドロップして、対象を指定することもできます）
  ※ 言語設定（settings.xml）は Steam 版と Amazon Games 版で共通です。
     もう一方がまだ日本語化されている場合、言語設定はそのまま残ります。

■ 仕組み（変更されるもの）
  ・BundlePC\Fonts の 11 種類のフォント（.fnt / .png）を日本語入りに置き換えます。
  ・BundlePC\Language\it.csv（イタリア語）を日本語テキストに置き換えます。
    ※ 国旗で選べる言語枠をひとつ日本語用に使っています。
  ・BundlePC\Sprites\ui\ui_2[8888].png のイタリア国旗を日の丸に描き換えます。
  ・ドキュメント\My Games\SteamWorld Dig\settings.xml の言語設定を「it」にします。
  元のファイルはすべて「SWDig-JP-backup」フォルダに保存されます。

■ 注意
  ・ゲーム内の言語選択画面では、日の丸の国旗が日本語です。
    （パッチを当てている間はイタリア語を選べません）
  ・Steam の「ゲームファイルの整合性を確認」を行うと、フォントが元に戻り、
    日本語の文字が表示されなくなります。その場合も install.bat を再実行してください。
    Amazon Games 版で、アプリによる修復や再インストールをした場合も同じです。
  ・看板など、絵として描かれた英語は翻訳していません。

■ 非公式・非営利について
  ・本パッチは有志による非公式のものです。Image & Form（Thunderful）をはじめとする
    権利者とは一切関係がなく、権利者の承認を受けたものではありません。
  ・本パッチは非営利で、無料で配布しています。有償での販売・配布はできません。
  ・権利者から要請があった場合は、ただちに公開を停止します。
  ・本パッチの使用は自己責任でお願いします。使用によって生じたいかなる損害についても、
    作者は責任を負いません。
  ・本パッチについて、権利者へ問い合わせることはお控えください。

■ ライセンス
  ・翻訳テキストおよびツール：改変・再配布自由
    （ただし上記「非公式・非営利について」の範囲内でお願いします）
  ・BIZ UDPゴシック（font\BIZUDPGothic-Bold.ttf）：SIL Open Font License 1.1
    Copyright 2022 The BIZ UDGothic Project Authors
    ライセンス全文はこのファイルの末尾と font\OFL.txt にあります。
  ・SteamWorld Dig は Image & Form（Thunderful）の作品です。

■ 付録：SIL Open Font License 1.1（BIZ UDPゴシック）

Copyright 2022 The BIZ UDGothic Project Authors (https://github.com/googlefonts/morisawa-biz-ud-mincho)

This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
https://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded, 
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
