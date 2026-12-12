# UnitStack3 | 文明 VI 单位堆叠

在《文明 VI》单人游戏的高级设置中选择每格单位堆叠上限，默认 **3**。进入游戏后，点击顶部快捷栏的三层图标即可查看本局设置。界面支持简体中文和英文。

作者：**海盏灯L4NTERN** · [MIT 许可证](LICENSE)

## 安装与升级

1. [下载 ZIP](https://github.com/l4nternnn/UnitStack3/archive/refs/heads/main.zip)，解压后将 `UnitStack3-main` 重命名为 `UnitStack3`。
2. 将该文件夹放入游戏用户目录的 `My Games\Sid Meier's Civilization VI\Mods\`。确认文件路径为 `Mods\UnitStack3\UnitStack3.modinfo`，中间没有多套一层文件夹。
3. 在「额外内容」中启用「单位堆叠 3」，然后创建单人游戏。

从 v2 升级前请备份存档和 `Config/UnitStack3_Values.sql`。如有自定义值，保留该文件。旧版局内面板的临时设置不会迁移。为兼容旧档，沿用 v2 的 `AffectsSavedGames=0`，读档前请确认模组已启用。旧档没有开局预设时使用当前配置文件；改变上限或停用模组可能影响已有堆叠，建议先用存档副本验证。

## 设置

1. 在「创建游戏 → 高级设置」中找到「单位堆叠上限」。可选沿用配置文件，或指定 1、2、3、4、5、10、99。1 为原版参数值。
2. 可选「强制启用全单位堆叠标记」。默认关闭，保留已有的 `Units.Stackable` 标记。开启会修改所有单位类型，可能影响单位放置，建议先在测试局使用。
3. 进局后点击顶部快捷栏的三层图标，查看数据库上限、开局预设和带标记的单位类型数量。再次点击、点「关闭」或按 Esc 收起。

自定义 1–999 的其他整数时，退出游戏，修改 `Config/UnitStack3_Values.sql` 中 `UPDATE GlobalParameters` 的数字，再选择「沿用配置文件」创建新局。旧配置中若有未注释的 `UPDATE Units SET Stackable = 1;`，关闭开局复选框也不会撤销它。要使用原生标记，请先注释该行。

**适用范围：** 模组调整 `GlobalParameters.PLOT_UNIT_LIMIT`，不替换游戏的移动、战斗、编队或单位放置逻辑。局内面板只读。数据库上限不代表所有单位组合都能同格，极大值和 AI 行为需实机验证。不支持多人或热座。

## 加载顺序与排查

| 阶段 | 文件 | 作用 |
|---|---|---|
| 前端 | `Config/Setup.sql` | 注册单人高级设置和预设列表 |
| 500 | `UnitStack3.sql` | 缺少参数时补入 3 |
| 501 | `Config/UnitStack3_Values.sql` | 读取文件默认值 |
| 510 | `Config/Limit*.sql` | 仅加载开局数字预设匹配的脚本 |
| 511 | `Config/AllStackable.sql` | 仅强制开启时加载 |
| 900 | `UI/UnitStack3_Panel.xml`、同名 Lua | 挂载顶栏入口并显示本局数据 |

`UnitStack3.modinfo` 的 `ConfigurationValueMatches` 决定条件脚本是否加载。没有预设时沿用配置文件。中英文文案在 `Text/UnitStack3_Text.xml`。

日志目录：`%LOCALAPPDATA%\Firaxis Games\Sid Meier's Civilization VI\Logs\`。查看 `Modding.log` 中实际加载的 SQL、`Database.log` 的数据库错误和 `Lua.log` 中的 `[UnitStack3]`。其他模组可能覆盖同一参数。

若读档后入口消失，先检查 `Modding.log` 中本次 `Configure Content` 下的 `Target Mods` 是否包含本模组 ID，再找 `UpdateDatabase - Loading UnitStack3.sql`。仅出现在 `Enabled Mods` 或前端加载了 `Config/Setup.sql`，不代表该局加载了模组。

开发验证：使用 Python 3 运行 `python tests/check_setup.py`，可追加游戏 `Cache` 目录路径。脚本只读打开 `DebugConfiguration.sqlite` 和 `DebugGameplay.sqlite`，在内存副本中模拟条件加载，检查出厂配置、预设、界面和翻译。此测试不代替游戏内开局和读档测试。
