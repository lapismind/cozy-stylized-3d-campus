# Cozy Stylized 3D — Asset Viewer

Windows 原生资产展览器，浏览校园、街区、商场、办公室与城镇五类资产。

## 打开 / Quick start

- 双击项目根目录的 `Start-AssetViewer.cmd`。预览图不需要 Blender、Python、Node.js 或联网。
- 在左侧选择场景或物件，翻阅右侧原始渲染图；双击图像可打开原图。
- **打开 3D 展厅**：使用已安装的 Blender。默认实体材质色，方便拖动旋转和缩放；小键盘 0 切换至模型自己的相机。
- **材质模式 3D**：Blender 实时材质预览，非 Cycles 展图。首次加载可能稍慢。
- **室内平视**：只对原校园已配置场景提供；其他资产可在 Blender 中自行查看角度。
- 可以通过环境变量 `BLENDER_BIN` 指定 Blender 可执行文件；否则依次寻找 PATH、标准安装目录，未找到时由用户选择本机的 blender.exe。推荐 Blender 4.5 LTS 或兼容版本。

Double-click the root launcher. The image gallery needs no Blender or internet. Opening a 3D inspection requires a local Blender installation; the picker appears if automatic discovery fails.

## 文件安全 / Inspection scope

3D 检查开启独立 Blender 窗口，关闭自动脚本执行，并将模型保存到临时检查副本。源文件不被覆盖；正常退出后清理临时副本。若需保留自己的修改，请另存到自己的目录。第三方共享文件应先核对可信来源；启动器采用 RemoteSigned 的单进程执行策略，不要求修改系统设置。

此处仅是静态资产浏览器，不是游戏。实时材质、漫游视角、材质色和离线渲染可能不同。不提供角色碰撞、路线保证或运行时交互。

All 3D viewing happens in a temporary editable copy. Auto-running Blender scripts is disabled; the source remains untouched. Save your own edited copy explicitly if desired.

## 目录与校验 / Catalog

旧校园资源仍在根 `_out/` 中；新增四套分别位于：

- `_out/neighborhood/`
- `_out/mall/`
- `_out/office/`
- `_out/town/`

`viewer/catalog.json` 与 `viewer/catalog.d/*.json` 保存展览项目。字段为 `group`、`name`、`images`，以及可选 `blend`、`collection`（模型中的**确切集合名**；含点号合法）。图片和模型路径相对于根 `_out`。无 blend 的条目是纯图片图录。绝对路径、目录逃逸、重解析链接和不支持的预览扩展会被拒绝；目录内容不是可执行代码。

通过实际入口执行不打开窗口的目录及图像解码检查：

```powershell
.\Start-AssetViewer.cmd -CatalogTest
```

完整 WinForms 展示测试，可自行运行 `-SelfTest`，将截图保存到系统临时目录。不修改模型。

v2.0.0: 183 catalogue entries, 358 image references and 72 distinct native Blender files across five packs. See the repository license notices for MIT viewer code, CC BY 4.0 original assets and the separate third-party font licenses.
