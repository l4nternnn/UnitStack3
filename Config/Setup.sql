INSERT INTO Parameters
    (ParameterId, Name, Description, Domain, DefaultValue, ConfigurationGroup,
     ConfigurationId, GroupId, SortIndex, SupportsLANMultiplayer,
     SupportsInternetMultiplayer, SupportsHotSeat, SupportsPlayByCloud)
VALUES
    ('US3_Preset', 'LOC_US3_LIMIT', 'LOC_US3_LIMIT_TIP', 'US3_Limits', 0,
     'Game', 'US3_PRESET', 'AdvancedOptions', 2100, 0, 0, 0, 0),
    ('US3_ForceStack', 'LOC_US3_ALLSTACK', 'LOC_US3_ALLSTACK_TIP', 'bool', 0,
     'Game', 'US3_FORCE_STACK', 'AdvancedOptions', 2110, 0, 0, 0, 0);

INSERT INTO DomainValues (Domain, Value, Name, SortIndex) VALUES
    ('US3_Limits',  0, 'LOC_US3_FILE', 0),
    ('US3_Limits',  1, '1', 1),
    ('US3_Limits',  2, '2', 2),
    ('US3_Limits',  3, '3', 3),
    ('US3_Limits',  4, '4', 4),
    ('US3_Limits',  5, '5', 5),
    ('US3_Limits', 10, '10', 10),
    ('US3_Limits', 99, '99', 99);
