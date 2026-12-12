# ELF-MN1 Cube (Godot / OpenXR)

ソニーの空間再現ディスプレイ ELF-MN1 に、Godot 4 で立方体を立体表示する最小サンプルです。
ソニーが公開している Unity 用の SDK などは使わず、Godot 標準の OpenXR 機能だけで動作します。

> **非公式のサンプルです。** ソニーとは無関係で、ソニーのサポート対象外です。
> ELF-MN1 向けに公式に提供されているのは Unity 用のプラグインです。利用条件（商用利用を含む）は
> [ソニーの開発者サイト](https://xyn.sony.net/ja/developer/spatial-reality-display-mini) で確認してください。

![左右の目の画像](docs/images/eye_pictures.png)

*このサンプルが描画する左右の目の画像（左が左目、右が右目）。見る人がパネルの正面 40 cm にいるときの画像です。*

## 必要なもの

| 必要なもの | 補足 |
|---|---|
| Windows PC | |
| ELF-MN1 | スタンドに立てた通常の置き方で使います。 |
| [Spatial Reality Display Settings](https://xyn.sony.net/ja/developer/setup/spatial-reality-display-mini/download-info2) 3.0.0 | インストールすると、ソニーの OpenXR ランタイムが、使用するランタイムとして登録されます。 |
| [Godot](https://godotengine.org/) 4.8 以降 | 標準版で動作します。C# 版は不要です。Godot 4.7 を使う場合は[バージョン](#バージョン)を参照してください。 |

動作を確認した組み合わせは次のとおりです。

| 項目 | バージョン |
|---|---|
| Godot | 4.8（4.7.2 でも確認） |
| Spatial Reality Display Settings | 3.0.0.10220 |
| OS | Windows 11 |
| グラフィックス API | Direct3D 12 |

## バージョン

Godot のバージョンごとに[リリース](https://github.com/YamaguchiAHI/elf-mn1-godot-sample/releases)を用意しています。
どちらもサンプルの動作は同じで、違うのはプロジェクトを保存した Godot のバージョンと、解説に載せたエディタの画像です。

| リリース | Godot |
|---|---|
| [v1.1.0](https://github.com/YamaguchiAHI/elf-mn1-godot-sample/releases/tag/v1.1.0)（最新） | 4.8 |
| [v1.0.0](https://github.com/YamaguchiAHI/elf-mn1-godot-sample/releases/tag/v1.0.0) | 4.7 |

Godot 4.7 を使う場合は v1.0.0 をダウンロードしてください。

## 動かし方

1. ELF-MN1 を接続し、Spatial Reality Display Settings で認識されていることを確認します。
2. このフォルダを Godot で開き、F5 キーで実行します。

コマンドラインから実行する場合は、次のコマンドを使います。

```
godot --path . --xr-mode on
```

ELF-MN1 の画面で、パネルの中央で立方体が回転し、その上に青い球が浮かんでいれば成功です。
ディスプレイがないなどの理由で OpenXR が開始されないときや、`--xr-mode off` を付けて起動したときは、同じ立方体と球を PC のウィンドウに表示します。

## シーンにモデルを置く

エディタでシーンに置いたモデルも、スクリプトが作成した立方体と同じように立体表示されます。
このサンプルでは glTF の球のモデル `models/sphere.glb` を Sphere ノードとして置いています。

シーンの ViewSpace ノードは、ELF-MN1 が立体表示できる範囲をエディタの 3D ビューに線で表示します。
青い箱が立体表示できる範囲、水色の四角形がパネルで、Unity 用の SDK がシーンビューに表示する範囲と同じ形です。
線は実行中には表示しません。

![エディタに表示した立体表示できる範囲](docs/images/editor_view_space.png)

ワールドの 1 単位は実物の 1 m で、箱の大きさは約 6.8 × 12.3 × 5.8 cm です。
メートル単位で作られた一般的なモデルは、この箱に収まる大きさまで縮小して置きます。
詳しくは[仕組みの解説](docs/how-it-works.md#シーンにモデルを置く)で説明しています。

## ファイル

| ファイル | 内容 |
|---|---|
| `main.gd` | 描画の処理を書いたスクリプト。カメラ、ライト、立方体は起動時にこのスクリプトが作成します。 |
| `main.tscn` | `main.gd` をアタッチした Node3D（Main）と、その子の ViewSpace と Sphere を含むシーン |
| `view_space.gd` | 立体表示できる範囲をエディタに表示するスクリプト。ViewSpace にアタッチしています。 |
| `models/sphere.glb` | シーンに置いた 3D モデルの例（直径 2.4 cm の球） |
| `project.godot` | OpenXR と描画の設定 |
| `openxr_action_map.tres` | Godot が作成した既定のアクションマップ（このサンプルは入力を使いません） |
| `docs/` | 仕組みの解説（`how-it-works.md` と PDF 版）、画像（`images/`）、図の元データの SVG（`src/`）。Godot には読み込まれません。 |

## Godot の設定

このサンプルは必要な設定を `project.godot` に書いてあるため、動かすときに Godot で設定を変更する必要はありません。
ソニーの OpenXR ランタイムは Spatial Reality Display Settings をインストールした時点で登録されるため、ランタイムを選択する操作も不要です。

ゼロからプロジェクトをセットアップするときは、プロジェクト設定で次の 4 つの項目を変更します。
項目が見つからないときは、プロジェクト設定の「高度な設定」をオンにしてください。
セットアップの詳しい手順は、設定画面の画像とともに[仕組みの解説](docs/how-it-works.md#ゼロからプロジェクトをセットアップする)で説明しています。

| プロジェクト設定の項目 | 値 | `project.godot` の書き方 |
|---|---|---|
| XR > OpenXR > Enabled | オン | `xr/openxr/enabled=true` |
| XR > Shaders > Enabled | オン | `xr/shaders/enabled=true` |
| Rendering > Renderer > Rendering Method | forward_plus | `rendering/renderer/rendering_method="forward_plus"` |
| Rendering > Rendering Device > Driver.windows | d3d12 | `rendering/rendering_device/driver.windows="d3d12"` |

Rendering Method の forward_plus は既定値のため、Godot が `project.godot` を保存するときに省略されます。

Direct3D 12 にするのは、ソニーのランタイムが Direct3D 11・12 と OpenGL に対応し、Vulkan には対応していないためです。
Godot の Windows 版は既定で Vulkan を使うので、変更しないと OpenXR が開始されません。

## コードの要点

描画のコードは `main.gd` の 1 ファイルだけで、要点は次の 3 つです。
シーンの組み立て、視錐台の計算、顔が外れたときの判定などの詳しい説明は[仕組みの解説](docs/how-it-works.md)にあります。印刷や配布に使える [PDF 版](docs/how-it-works.pdf)もあります。

### 長さの単位

ランタイムが返す長さは実寸の 10 倍で、パネルは 0.68 × 1.36 m として扱われます。
そのため `XROrigin3D.world_scale` を 0.1 にすると、Godot の 1 単位が実物の 1 m になります。

### 座標とパネル

| 項目 | 内容 |
|---|---|
| 原点 | パネル下辺の中央 |
| 軸の向き | y 軸が上、-z 方向が奥 |
| パネルの傾き | 垂直から 25 度後ろに倒れている |
| パネルの大きさ | 6.804 × 13.608 cm |

![座標の決め方](docs/images/fig_coordinates.png)

### 左右の目の画像の描き方

左右の目の画像は、エンジン標準の XR カメラではなく、スクリプトで作成したカメラで描画します。

ランタイムが目の位置を返すのは顔を検出している間だけで、顔が検出範囲から外れると描画に使えない視野角を返します。
そのため、エンジン標準の XR カメラのままでは画面が灰色一色になります。

このサンプルでは次の手順で描画しています。

1. 目ごとに `SubViewport` とカメラを用意します。
2. 最後に得られた目の位置から、パネルの四辺を通る視錐台で描画します。
3. XR の描画ではその 2 枚をそれぞれ左目用と右目用の画面に表示するだけです。

起動直後などにランタイムが返す、実際にはあり得ない目の位置は使いません。

![描画の流れ](docs/images/fig_render_flow.png)

## 補足

- 顔を検出していない間は、エンジン標準の XR カメラがランタイムの返す視野角を処理できないため、Godot のログに `Condition "p_top <= p_bottom" is true.` が出力され続けます。表示には影響しません。
- フレームレートは `project.godot` の `application/run/max_fps` で 60 fps に制限しています。

## ライセンス

このサンプルは [MIT License](LICENSE) で提供します。

ソニー、ELF-MN1、Spatial Reality Display、Godot、OpenXR など、記載の会社名や製品名は各社の商標または登録商標です。

---

## English

A minimal sample that shows a cube in 3D on Sony's Spatial Reality Display ELF-MN1 with Godot 4,
through Godot's built-in OpenXR only. No Sony SDK or plug-in is used or included.

> **Unofficial.** Not affiliated with or supported by Sony. Check
> [Sony's developer site](https://xyn.sony.net/en/developer/spatial-reality-display-mini) for the terms of use.

### Requirements

- A Windows PC and an ELF-MN1 on its stand
- Spatial Reality Display Settings 3.0.0 (installing it registers Sony's OpenXR runtime)
- Godot 4.8 or later (the standard build)

Tested with Godot 4.8 (and 4.7.2) and Spatial Reality Display Settings 3.0.0.10220 on Windows 11.

### Versions

The [releases](https://github.com/YamaguchiAHI/elf-mn1-godot-sample/releases) differ only in the Godot version the project is saved with and the editor pictures in the docs:
[v1.1.0](https://github.com/YamaguchiAHI/elf-mn1-godot-sample/releases/tag/v1.1.0) (latest) for Godot 4.8, and [v1.0.0](https://github.com/YamaguchiAHI/elf-mn1-godot-sample/releases/tag/v1.0.0) for Godot 4.7.

### Run

Open the folder in Godot and press F5, or run `godot --path . --xr-mode on`.
Without the display (or with `--xr-mode off`) the cube and the sphere are shown in the PC window instead.

### What matters (all in `main.gd`)

- Rendering is Forward+ on Direct3D 12. The runtime supports Direct3D 11, Direct3D 12 and OpenGL, not Vulkan.
- The runtime's lengths are ten times the real ones, so `XROrigin3D.world_scale` is 0.1.
- The origin is the middle of the panel's lower edge, y is up and -z is away from the viewer.
  The panel leans back 25 degrees from upright and measures 6.804 × 13.608 cm.
- Each eye's picture is drawn by a camera of the script's own, through the panel's four edges.
  The runtime gives no usable view while it detects no face, and the engine's XR camera then leaves the panel grey.
- Nodes placed in the scene in the editor are shown in 3D as well: `models/sphere.glb` is an example.
  The `ViewSpace` node (`view_space.gd`) draws, in the editor only, the box the display shows things in and the panel, as the Unity SDK does.

Step-by-step instructions for setting up a project from scratch and a longer explanation, in Japanese with screenshots, diagrams and code, are in [docs/how-it-works.md](docs/how-it-works.md) (also as a [PDF](docs/how-it-works.pdf)).

### License

[MIT License](LICENSE). Sony, ELF-MN1, Spatial Reality Display, Godot, OpenXR and other names used here are
trademarks or registered trademarks of their respective owners.
