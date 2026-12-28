param([switch]$SelfTest,[switch]$CatalogTest)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$here=$PSScriptRoot
$root=[IO.Path]::GetFullPath((Join-Path $here '..\_out'))
$script:blender=$env:BLENDER_BIN
if(-not $script:blender){
    $command=Get-Command blender.exe -ErrorAction SilentlyContinue
    if($command){$script:blender=$command.Source}
    else{
        $standard=Join-Path $env:ProgramFiles 'Blender Foundation'
        if(Test-Path -LiteralPath $standard){
            $found=Get-ChildItem -LiteralPath $standard -Directory | Sort-Object Name -Descending | ForEach-Object {Join-Path $_.FullName 'blender.exe'} | Where-Object {Test-Path -LiteralPath $_} | Select-Object -First 1
            if($found){$script:blender=$found}
        }
    }
}
function ResolveAsset([string]$relative){
    if([IO.Path]::IsPathRooted($relative)){throw 'Absolute asset path not allowed'}
    $full=[IO.Path]::GetFullPath((Join-Path $root $relative))
    if(-not $full.StartsWith($root+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)){throw 'Asset outside _out'}
    # Catalog references may not redirect through symlinks/junctions.
    $node=$full
    while($node -and $node.StartsWith($root,[StringComparison]::OrdinalIgnoreCase)){
        if(Test-Path -LiteralPath $node){
            $item=Get-Item -LiteralPath $node -Force
            if(($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw 'Reparse-point asset path not allowed'}
        }
        if($node -eq $root){break}
        $node=[IO.Path]::GetDirectoryName($node)
    }
    return $full
}
$records=(Get-Content -LiteralPath (Join-Path $here 'catalog.json') -Encoding UTF8 -Raw | ConvertFrom-Json)
$extDir=Join-Path $here 'catalog.d'
if(Test-Path -LiteralPath $extDir){
    foreach($file in Get-ChildItem -LiteralPath $extDir -Filter '*.json' -File | Sort-Object Name){
        try{$records+=(Get-Content -LiteralPath $file.FullName -Encoding UTF8 -Raw | ConvertFrom-Json)}catch{if($CatalogTest){throw}; Write-Warning "Skipped $($file.Name): $_"}
    }
}
$valid=New-Object 'System.Collections.Generic.List[Object]'
foreach($row in $records){
    try{
        if(!$row.group -or !$row.name){throw 'Invalid record'}
        $pics=@($row.images | ForEach-Object {
            $candidate=ResolveAsset $_
            if([IO.Path]::GetExtension($candidate) -notin '.png','.jpg','.jpeg'){throw 'Unsupported preview extension'}
            if(Test-Path -LiteralPath $candidate -PathType Leaf){$candidate}
            elseif($CatalogTest){throw "Missing preview: $_"}
        })
        if($pics.Count -eq 0){if($CatalogTest){throw 'No preview'}; continue}
        $model=$null
        if($row.blend){
            $candidate=ResolveAsset $row.blend
            if([IO.Path]::GetExtension($candidate) -eq '.blend' -and (Test-Path -LiteralPath $candidate -PathType Leaf)){$model=$candidate}
            elseif($CatalogTest){throw "Missing or invalid model: $($row.blend)"}
        }
        if($row.collection -and $row.collection -notmatch '^[a-zA-Z0-9_ |.\-]{1,80}$'){throw 'Unsupported collection name'}
        $valid.Add([pscustomobject]@{Group=$row.group;Name=$row.name;Images=$pics;Model=$model;Collection=[string]$row.collection})
    }catch{if($CatalogTest){throw}; Write-Warning "Skipped entry $($row.name): $_"}
}
if($valid.Count -eq 0){throw 'No usable rendered asset previews'}
if($CatalogTest){
    if($valid.Count -ne @($records).Count){throw 'Catalog row count mismatch'}
    $modelCount=@($valid|ForEach-Object {$_.Model}|Where-Object {$_}|Sort-Object -Unique).Count
    $imageCount=($valid|ForEach-Object {$_.Images.Count}|Measure-Object -Sum).Sum
    $decoded=0
    foreach($asset in $valid){
        foreach($path in $asset.Images){
            $stream=[IO.File]::OpenRead($path)
            try{
                $image=[Drawing.Image]::FromStream($stream,$false,$true)
                try{
                    if($image.Width -lt 1 -or $image.Height -lt 1){throw "Invalid image size: $path"}
                    $decoded++
                }finally{$image.Dispose()}
            }finally{$stream.Dispose()}
        }
    }
    if($decoded -ne $imageCount){throw 'Preview decode count mismatch'}
    Write-Output ("COZY_CATALOG_TEST entries="+$valid.Count+" images="+$imageCount+" decoded="+$decoded+" models="+$modelCount)
    exit 0
}
$form=New-Object System.Windows.Forms.Form
$form.Text='Cozy Stylized 3D | 微缩手作资产展'
$form.StartPosition='CenterScreen'
$form.Size=New-Object Drawing.Size(1320,860)
$form.MinimumSize=New-Object Drawing.Size(1160,660)
$form.Font=New-Object Drawing.Font('Microsoft YaHei UI',10)
$form.BackColor=[Drawing.Color]::FromArgb(243,239,230)
$split=New-Object System.Windows.Forms.SplitContainer
$split.Dock='Fill'
$split.Size=New-Object Drawing.Size(1280,820)
$split.Panel1MinSize=200
$split.SplitterDistance=300
$form.Controls.Add($split)
$tree=New-Object System.Windows.Forms.TreeView
$tree.Dock='Fill'
$tree.FullRowSelect=$true
$tree.HideSelection=$false
$tree.BackColor=[Drawing.Color]::FromArgb(249,246,238)
$tree.BorderStyle='None'
$groups=@{}
foreach($row in $valid){
    if(!$groups.ContainsKey($row.Group)){$groups[$row.Group]=$tree.Nodes.Add($row.Group)}
    $node=$groups[$row.Group].Nodes.Add($row.Name)
    $node.Tag=$row
}
$tree.ExpandAll()
$split.Panel1.Controls.Add($tree)
$layout=New-Object System.Windows.Forms.TableLayoutPanel
$layout.Dock='Fill'
$layout.ColumnCount=1
$layout.RowCount=4
$layout.RowStyles.Add((New-Object Windows.Forms.RowStyle('Absolute',54)))|Out-Null
$layout.RowStyles.Add((New-Object Windows.Forms.RowStyle('Percent',100)))|Out-Null
$layout.RowStyles.Add((New-Object Windows.Forms.RowStyle('Absolute',50)))|Out-Null
$layout.RowStyles.Add((New-Object Windows.Forms.RowStyle('Absolute',70)))|Out-Null
$split.Panel2.Controls.Add($layout)
$title=New-Object Windows.Forms.Label
$title.Dock='Fill';$title.Padding=New-Object Windows.Forms.Padding(16,0,0,0)
$title.Font=New-Object Drawing.Font('Microsoft YaHei UI',18,[Drawing.FontStyle]::Bold)
$title.TextAlign='MiddleLeft'
$layout.Controls.Add($title,0,0)
$pic=New-Object Windows.Forms.PictureBox
$pic.Dock='Fill'; $pic.SizeMode='Zoom'
$pic.BackColor=[Drawing.Color]::FromArgb(41,47,44)
$layout.Controls.Add($pic,0,1)
$bar=New-Object Windows.Forms.FlowLayoutPanel
$bar.Dock='Fill'; $bar.Padding=New-Object Windows.Forms.Padding(8,5,0,0)
$layout.Controls.Add($bar,0,2)
function Button($label,$width){
    $b=New-Object Windows.Forms.Button
    $b.Text=$label; $b.Width=$width;$b.Height=34
    $b.FlatStyle='System'
    $bar.Controls.Add($b)
    return $b
}
$prev=Button '上一张' 85
$next=Button '下一张' 85
$page=New-Object Windows.Forms.Label;$page.Width=60;$page.Height=35;$page.TextAlign='MiddleCenter';$bar.Controls.Add($page)
$open=Button '打开 3D 副本' 150
$material=Button '材质模式 3D' 130
$eye=Button '房间平视' 110
$original=Button '打开原图' 100
$help=New-Object Windows.Forms.Label
$help.Dock='Fill';$help.Padding=New-Object Windows.Forms.Padding(10,4,10,0)
$help.Text="图库为已有高质量渲染；3D 是独立临时副本（材质模式首次加载较慢）。`r`nBlender：中键旋转，滚轮缩放，小键盘 0 切换作者相机。独立房间中 Shift+反引号 可漫游，Esc 退出；无游戏碰撞。"
$layout.Controls.Add($help,0,3)
$script:row=$null;$script:index=0
function RefreshPreview {
    if(!$script:row){return}
    $title.Text=$script:row.Name+'  ·  '+$script:row.Group
    $page.Text=('{0}/{1}' -f ($script:index+1),$script:row.Images.Count)
    $prev.Enabled=($script:index -gt 0)
    $next.Enabled=($script:index -lt ($script:row.Images.Count-1))
    $open.Enabled=$material.Enabled=([bool]$script:row.Model)
    $eye.Enabled=($open.Enabled -and ($script:row.Name -in '教室','宿舍','美术教室'))
    if($pic.Image){$old=$pic.Image;$pic.Image=$null;$old.Dispose()}
    $stream=[IO.File]::OpenRead($script:row.Images[$script:index])
    try{$temp=[Drawing.Image]::FromStream($stream);$pic.Image=New-Object Drawing.Bitmap($temp);$temp.Dispose()}finally{$stream.Dispose()}
}
$tree.add_AfterSelect({param($s,$e) if($e.Node.Tag){$script:row=$e.Node.Tag;$script:index=0;RefreshPreview}})
$prev.add_Click({if($script:index -gt 0){$script:index--;RefreshPreview}})
$next.add_Click({if($script:index -lt ($script:row.Images.Count-1)){$script:index++;RefreshPreview}})
$original.add_Click({if($script:row){Invoke-Item -LiteralPath $script:row.Images[$script:index]}})
$pic.add_DoubleClick({if($script:row){Invoke-Item -LiteralPath $script:row.Images[$script:index]}})
function LaunchModel([bool]$useMaterial,[bool]$eyeLevel=$false){
    if(!$script:row.Model){return}
    if(!$script:blender -or !(Test-Path -LiteralPath $script:blender -PathType Leaf)){
        $picker=New-Object Windows.Forms.OpenFileDialog
        $picker.Title="Select your installed Blender / 选择已安装的 Blender"
        $picker.Filter="Blender executable (blender.exe)|blender.exe|Executable (*.exe)|*.exe"
        if($picker.ShowDialog() -ne 'OK'){$picker.Dispose();return}
        $script:blender=$picker.FileName
        $picker.Dispose()
    }
    $helper=Join-Path $here 'blender_view.py'
    $args='--factory-startup --disable-autoexec -t 4 "'+$script:row.Model+'" --python "'+$helper+'"'+$(' --'+$(if($useMaterial){' --materials'}elseif($eyeLevel){' --eye'}else{''})+$(if($script:row.Collection){' --collection "'+$script:row.Collection+'"'}else{''}))
    Start-Process -FilePath $script:blender -ArgumentList $args -PassThru|Out-Null
}
$open.add_Click({LaunchModel $false})
$material.add_Click({LaunchModel $true})
$eye.add_Click({LaunchModel $false $true})
$form.add_FormClosed({if($pic.Image){$pic.Image.Dispose()}})
$tree.SelectedNode=$tree.Nodes[0].Nodes[0]
if($SelfTest){
    $form.StartPosition='Manual';$form.Location=New-Object Drawing.Point(-3000,-1500)
    $form.Show()
    [Windows.Forms.Application]::DoEvents()
    $split.SplitterDistance=255
    foreach($g in $tree.Nodes){
        foreach($n in $g.Nodes){
            $tree.SelectedNode=$n
            for($i=0;$i -lt $script:row.Images.Count;$i++){$script:index=$i;RefreshPreview;if(!$pic.Image){throw 'Image failed'}}
        }
    }
    $tree.SelectedNode=$tree.Nodes[0].Nodes[0]
    [Windows.Forms.Application]::DoEvents()
    $test=Join-Path ([IO.Path]::GetTempPath()) 'CozyStylized3D-viewer-selftest.png'
    $capture=New-Object Drawing.Bitmap($form.Width,$form.Height)
    $form.DrawToBitmap($capture,(New-Object Drawing.Rectangle(0,0,$form.Width,$form.Height)))
    $capture.Save($test,[Drawing.Imaging.ImageFormat]::Png)
    $capture.Dispose()
    $form.Close()
    Write-Output ("COZY_VIEWER_TEST entries="+$valid.Count+" images="+(($valid|ForEach-Object {$_.Images.Count}|Measure-Object -Sum).Sum)+" capture="+$test)
}else{
    $form.add_Shown({$split.SplitterDistance=255})
    [void]$form.ShowDialog()
}
