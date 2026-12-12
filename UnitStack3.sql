-- =====================================================================
--  单位堆叠 / Unit Stacking  ——  基础兜底值（LoadOrder 500）
--  真正生效的值来自 Config/UnitStack3_Values.sql（LoadOrder 501），
--  开局选择数字预设时，预设在 LoadOrder 510 覆盖配置文件中的上限。
-- =====================================================================

INSERT OR IGNORE INTO GlobalParameters (Name, Value) VALUES ('PLOT_UNIT_LIMIT', '3');
