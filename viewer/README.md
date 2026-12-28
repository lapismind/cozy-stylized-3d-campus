# Cozy Campus · 本地资产展

双击项目根目录的 `Start-AssetViewer.cmd`。无需安装 Python 包或启动游戏；Windows 原生窗口可浏览原有的高质量 Blender 渲染，双击图像打开原图。左边选房间或资产套装，下方切换视图。

- 打开 3D 副本：启动本地 Blender，默认实心材质色，响应更轻。中键围绕物体旋转、滚轮缩放；小键盘 0 使用作者原相机。
- 材质模式 3D：同样的 Blender 临时副本，启用实时材质预览。程序化材质保留，不依赖 GLB 烘焙；实时灯光与 Cycles 展图不同。首次编译可能较慢。
- 房间平视：教室、宿舍和美术教室可直接使用近似站立高度的观看视角。仅为查看独立模型，不是导航路线。
- 独立房间的 Blender 视口可用 Shift+` 开启 Blender 自带视角漫游（不是游戏，不提供行动任务或碰撞）。Esc 退出。整校园仅作为微缩全景展示，未专门制作游览路线。

3D 查看会把已选 Blender 文件复制到系统临时路径，正常退出清理该临时文件。不会改写原资产。请不要把检查副本另存覆盖原模型。启动器指定四线程，不重渲染图库。查看器不加载资产游戏项目。

## 添加展项
`catalog.json` 是已有资产目录，额外条目可以在 `catalog.d/*.json` 中维护。文件为数组，每个条目包含 group、name、blend、images；若 .blend 含多个独立展间，可增加可选 collection（Blender 集合的精确名称），路径相对 `_out`，示例：

    [{"group":"新增资产 R8","name":"展示间","blend":"round8/example.blend","images":["round8/example.png"]}]

只有实际存在的图片及 .blend 会成为可用操作；没有可用图片的条目会跳过；只有整校渲染图、暂无独立源文件的展项仅供图库浏览，3D 按钮停用，查看器不会执行 JSON 中的代码。为了避免多任务争用，不修改项目共享文档或重建任何源模型。

验证命令：`powershell -NoProfile -STA -ExecutionPolicy RemoteSigned -File viewer/Showcase.ps1 -SelfTest`（遍历全部展项图片，检查窗口及图像载入）。可通过 BLENDER_BIN 指定另外的已安装 Blender。


发布候选：已安装 Blender 无需配置 PATH；无法自动找到时会提示选择 blender.exe。Windows 若将网络下载标记为不受信任，应先核对来源再解除下载文件阻止，不需要修改全局执行策略。


第九轮加入 5 个新独立空间、17 张展图；嵌套集合实例现按实际网格范围取景。


第十轮加入 7 个独立户外展间、25 张精选展图；合计 48 展项与 134 张图。
