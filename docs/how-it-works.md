# 仕組みの解説

このページでは、ゼロからプロジェクトをセットアップする手順と、`main.gd` が ELF-MN1 に立方体などを描画する仕組みを説明します。
サンプルを動かすだけなら、[README](../README.md) の手順で十分です。

- [ゼロからプロジェクトをセットアップする](#ゼロからプロジェクトをセットアップする)
- [長さの単位](#長さの単位)
- [座標の決め方](#座標の決め方)
- [目ごとのカメラで描画する](#目ごとのカメラで描画する)
- [パネルを窓に見立てて描画する](#パネルを窓に見立てて描画する)
- [2 枚の画像を XR に渡す](#2-枚の画像を-xr-に渡す)
- [顔が外れたときの扱い](#顔が外れたときの扱い)
- [シーンにモデルを置く](#シーンにモデルを置く)
- [その他の設定](#その他の設定)

## ゼロからプロジェクトをセットアップする

この手順は、Godot 4.7.2、Spatial Reality Display Settings 3.0.0.10220、Windows 11 の環境で動作を確認しています。
ELF-MN1 を接続し、Spatial Reality Display Settings で認識されている状態から始めます。

### 1. プロジェクトを作成する

Godot のプロジェクトマネージャーで、レンダラーに Forward+ を選んで新しいプロジェクトを作成します。

### 2. プロジェクト設定を変更する

「プロジェクト」メニューの「プロジェクト設定」を開き、右上の「Advanced Settings（高度な設定）」をオンにしてから、次の 4 つの項目を変更します。

| 項目 | 値 |
|---|---|
| XR > OpenXR > Enabled | オン |
| XR > Shaders > Enabled | オン |
| Rendering > Renderer > Rendering Method | forward_plus |
| Rendering > Rendering Device > Driver.windows | d3d12 |

![XR > OpenXR の Enabled をオンにする](images/settings_openxr_enabled.png)

*XR > OpenXR の Enabled をオンにします。*

![XR > Shaders の Enabled をオンにする](images/settings_shaders_enabled.png)

*XR > Shaders の Enabled もオンにします。*

![Rendering Method を forward_plus にする](images/settings_rendering_method.png)

*Rendering > Renderer の Rendering Method を forward_plus にします。Forward+ でプロジェクトを作成した場合は、すでにこの値になっています。*

![Driver.windows を d3d12 にする](images/settings_driver_windows.png)

*Driver.windows を、既定の vulkan から d3d12 に変更します。検索欄に「driver」と入力すると、項目を見つけやすくなります。*

Direct3D 12 にするのは、ソニーのランタイムが Direct3D 11・12 と OpenGL に対応し、Vulkan には対応していないためです。
変更後は設定を反映するためにエディタを再起動します。

OpenXR をオンにすると、Godot が既定のアクションマップ `openxr_action_map.tres` を作成します。
このサンプルは入力を使わないため、このファイルは作成されたままで構いません。

### 3. スクリプトとシーンを用意する

1. このリポジトリの `main.gd` をプロジェクトのフォルダにコピーします。
2. 新しいシーンを作成し、ルートノードを Node3D にして `main.gd` をアタッチします。カメラやライトなどはすべて `main.gd` が起動時に作成するため、シーンには置きません。
3. シーンを保存し、プロジェクト設定の Application > Run > Main Scene でメインシーンに指定します。

立体表示できる範囲をエディタで確認したいときは、`view_space.gd` もコピーし、ルートノードの子に Node3D を追加してアタッチします（[立体表示できる範囲を表示する](#立体表示できる範囲を表示する)）。

### 4. 実行する

F5 キーを押すか、次のコマンドで実行します。

```
godot --path <プロジェクトのフォルダ> --xr-mode on
```

ELF-MN1 の画面で、パネルの中央に浮かんだ立方体が回転していれば成功です。
OpenXR が開始されないときは、立方体を PC のウィンドウに表示し、ログに `OpenXR is not running: showing the cube in this window only.` を出力します。
その場合は、手順 2 の設定（特に Driver.windows）と、Spatial Reality Display Settings でディスプレイが認識されているかを確認してください。

### このサンプルの project.godot との違い

ここまでの手順で必要な設定は、上の 4 つだけです。
このサンプルの `project.godot` では次の値も変更していますが、これらを変更しなくても動作します。

| 項目 | `project.godot` の書き方 | 値の意味 |
|---|---|---|
| Application > Run > Max FPS | `application/run/max_fps=60` | フレームレートを 60 fps に制限する |
| Display > Window > Size | `display/window/size/viewport_width=540`、`viewport_height=1080` | PC のウィンドウをパネルと同じ縦長の比率にする |
| Rendering > Anti Aliasing > Quality > MSAA 3D | `rendering/anti_aliasing/quality/msaa_3d=2` | PC のウィンドウの MSAA を 4× にする（目ごとの画像は `main.gd` で 4× に設定） |

![Max FPS を 60 にする](images/settings_max_fps.png)

*Application > Run の Max FPS を 60 に設定した画面。*

## 長さの単位

ソニーの OpenXR ランタイムが返す長さは実物の 10 倍で、パネルは 0.68 × 1.36 m として扱われます。
そこで `XROrigin3D.world_scale` を 0.1 にして、Godot の 1 単位が実物の 1 m になるようにしています。

![world_scale](images/fig_world_scale.png)

```gdscript
## The runtime gives every length ten times its real size (the panel as 0.68 x 1.36 m).
const RUNTIME_TO_METRES := 0.1

_origin = XROrigin3D.new()
_origin.world_scale = RUNTIME_TO_METRES
```

## 座標の決め方

ワールド座標はスタンドに立てた状態の ELF-MN1 に合わせ、次のように決めています。

| 項目 | 内容 |
|---|---|
| 単位 | m |
| 原点 | パネル下辺の中央 |
| 軸の向き | y が上、−z が奥 |
| パネルの傾き | 垂直から 25° 後ろに倒れている |
| パネルの大きさ | 6.804 × 13.608 cm |

![座標の決め方](images/fig_coordinates.png)

コードでは、パネル面に沿って上に向かう方向を `_along`、パネルから手前に向かう方向を `_out`、パネルの中央を `_middle` としています。
一辺 3 cm の立方体はパネルの中央に置いてあり、半分がパネル面より手前に出ます。

```gdscript
const TILT := deg_to_rad(25.0)
const PANEL := Vector2(0.06804, 0.13608)

var _along := Vector3(0.0, cos(TILT), -sin(TILT))
var _out := Vector3(0.0, sin(TILT), cos(TILT))
var _middle := _along * PANEL.y * 0.5
```

ランタイムから目の位置が届くまでは、パネル中央から `_out` 方向に 40 cm、左右に ±3.2 cm の位置を目の初期位置として使います。

## 目ごとのカメラで描画する

左右の目の画像は、エンジン標準の `XRCamera3D` ではなく、スクリプトで作成した目ごとのカメラで描画します。
`XRCamera3D` は、その 2 枚の画像を画面に表示するためだけに使います。

![描画の流れ](images/fig_render_flow.png)

1. 目ごとに `SubViewport` と `Camera3D` を 1 組ずつ用意します。
   `SubViewport` はランタイムが要求するサイズ（`get_render_target_size()`）で作成し、MSAA を 4× にして毎フレーム描画し直します。
2. 各カメラを目の位置に置き、パネルの四辺を通る視錐台で描画します（次の節）。
3. 2 枚の画像をシートに貼り、`XRCamera3D` で映します（その次の節）。

目のカメラにシートが映らず、`XRCamera3D` に立方体などが映らないように、レイヤーを分けています。

| 対象 | レイヤー |
|---|---|
| 立方体などの通常のオブジェクト | 既定のレイヤー 1 |
| シート | 20 |
| 目のカメラの `cull_mask` | 20 以外 |
| `XRCamera3D` の `cull_mask` | 20 のみ |

## パネルを窓に見立てて描画する

目のカメラは `Basis(RIGHT, _along, _out)` で向きを固定し、目の位置からパネルに正対させます。
そのうえで `PROJECTION_FRUSTUM` の視錐台をずらし、視錐台の四辺がパネルの縁を通るようにします。
こうすると、パネルが現実の空間に開いた窓のように見えます。

![目ごとのカメラの視錐台](images/fig_eye_frustum.png)

`Camera3D.size` はニア面での視錐台の高さで、パネルの高さに `NEAR / away` を掛けてニア面の大きさに縮めた値にします（`away` は目からパネル面までの距離）。
`frustum_offset` はニア面の中心をカメラの正面からずらす量で、目から見たパネル中央の位置に同じく `NEAR / away` を掛けた値にします。

```gdscript
for i in 2:
	var from_panel := _eyes[i] - _middle
	var away := from_panel.dot(_out)
	var camera := _eye_cameras[i]
	camera.global_transform = Transform3D(Basis(Vector3.RIGHT, _along, _out), _eyes[i])
	camera.size = PANEL.y * NEAR / away
	camera.frustum_offset = Vector2(-from_panel.x, -from_panel.dot(_along)) * NEAR / away
```

次の 2 枚は、目のカメラが実際に描画した画像です（左が左目、右が右目）。
見る人が動くと、パネルの縁の位置は変わらず、立方体と球の見え方だけが変わります。

![正面 40 cm からの左右の目の画像](images/eye_pictures.png)

*見る人がパネルの正面 40 cm にいるとき。*

![右へ 12 cm 動いたときの左右の目の画像](images/eye_pictures_moved.png)

*見る人が右へ 12 cm、上へ少し動いたとき。立方体の右側の面が広く見えます。*

## 2 枚の画像を XR に渡す

シートは 2 × 2 の `QuadMesh` で、頂点を変換せずに画面全体を覆うように置きます。
シェーダーは `VIEW_INDEX` を参照し、左目（0）には左目の画像を、右目（1）には右目の画像を表示します。

```glsl
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, skip_vertex_transform, fog_disabled;
uniform sampler2D left_eye : source_color, filter_linear;
uniform sampler2D right_eye : source_color, filter_linear;
void vertex() {
	POSITION = vec4(VERTEX.xy, 0.5, 1.0);
}
void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	ALBEDO = VIEW_INDEX == 0 ? texture(left_eye, uv).rgb : texture(right_eye, uv).rgb;
}
```

シートはワールド内の決まった位置に置かれていないため、`custom_aabb` を大きく設定して、視野の外としてカリングされないようにしています。

## 顔が外れたときの扱い

目ごとのカメラで描画するのは、顔が検出範囲から外れても表示が崩れないようにするためです。

ランタイムが目の位置を返すのは顔を検出している間だけで、顔が検出範囲から外れると描画に使えない視野角を返します。
そのため、`XRCamera3D` だけで描画していると画面が灰色一色になります。

![顔が外れたときの違い](images/fig_face_lost.png)

このサンプルは最後に得られた正しい目の位置を `_eyes` に保持し、その位置から描画を続けます。
起動直後などにランタイムが一瞬だけ返す、実際にはあり得ない目の位置も使いません。
目の位置は次の条件をすべて満たすときだけ受け取ります。

- ランタイムが左右 2 つのビューを持ち、頭（`head`）を追跡している
- 左右の目の射影行列の値（`x.x` と `y.y`）が有限で、0.01 より大きい
- 目がパネルより `_out` 方向に 8 cm 以上手前にある
- パネル中央から両目の中点までの距離が 20 cm〜1.5 m である
- 左右の目の間隔が 10 cm 未満である

```gdscript
func _runtime_sees_a_viewer(xr: XRInterface) -> bool:
	if xr == null or xr.get_view_count() < 2:
		return false
	var head := XRServer.get_tracker(&"head") as XRPositionalTracker
	if head != null:
		var pose := head.get_pose(&"default")
		if pose == null or not pose.has_tracking_data:
			return false
	for view in 2:
		var p: Projection = xr.get_projection_for_view(view, 1.0, NEAR, FAR)
		if not (is_finite(p.x.x) and is_finite(p.y.y) and p.x.x > 0.01 and p.y.y > 0.01):
			return false
	return true
```

顔を検出していない間は、`XRCamera3D` がランタイムの返す視野角を処理できないため、Godot のログに `Condition "p_top <= p_bottom" is true.` が出力され続けます。
表示には影響しません。

## シーンにモデルを置く

目のカメラはシーンのノードと同じワールドを描画するため、エディタでシーンに置いたモデルも、スクリプトが作成した立方体と同じように立体表示されます。
目のカメラの `cull_mask` はレイヤー 20 以外なので、レイヤー 1〜19 に置いたノードが映ります。

このサンプルでは直径 2.4 cm の球のモデル `models/sphere.glb`（glTF）を Sphere ノードとして、立方体の上（y = 10.3 cm、z = −4 cm）に置いています。
ワールドの 1 単位は実物の 1 m です。
メートル単位で作られた一般的なモデルはそのままではパネルより大きいため、次に説明する範囲に収まるまで縮小して置きます。

### 立体表示できる範囲を表示する

ViewSpace ノードにアタッチした `view_space.gd` は、ELF-MN1 が立体表示できる範囲を、エディタの 3D ビューに線で表示します。
青い箱が立体表示できる範囲、水色の四角形がパネルで、Unity 用の SDK がシーンビューに表示する範囲と同じ形です。

![エディタに表示した立体表示できる範囲](images/editor_view_space.png)

*エディタの 3D ビューに表示した、立体表示できる範囲（青）とパネル（水色）。球のモデルは範囲の中にあります。立方体は実行時に作成されるため、エディタには表示されません。*

箱の幅はパネルの幅（6.804 cm）、高さはパネルの上端の高さ（13.608 cm × cos 25° ≈ 12.3 cm）、奥行きはパネルの上端が奥に倒れた距離（13.608 cm × sin 25° ≈ 5.8 cm）です。
パネルは箱の手前の下辺から奥の上辺まで斜めに通ります。

```gdscript
var w := Main.PANEL.x * 0.5
var h := Main.PANEL.y * cos(Main.TILT)
var d := Main.PANEL.y * sin(Main.TILT)
```

ノードは原点に置き、回転と拡大縮小は既定のままにします。
線は実行中には表示しませんが、インスペクターで Show In Game をオンにすると、実行中も左右の目の画像に表示します。

## その他の設定

- フレームの間隔はランタイムが決めるため、垂直同期はオフにしています。
- フレームレートは `project.godot` の `application/run/max_fps` で 60 fps に制限しています。
- カメラのニア面は 1 cm、ファー面は 10 m です。
- ディスプレイがないときや `--xr-mode off` で起動したときなど、OpenXR が開始されないときは、パネルの正面 40 cm の位置にカメラを 1 台だけ置き、PC のウィンドウに表示します。
