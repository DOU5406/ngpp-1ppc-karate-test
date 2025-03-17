Feature: MSQL database utility
  Background:
    * def sql_utility = Java.type('com.krogerqa.oneppc.utils.SqlUtility')
    * def sql_server_session = sql_utility.getSqlConnection( microsoft_sql_db_url, microsoft_sql_db_user,  microsoft_sql_db_password )

  @delete_pos_bad_data
  Scenario: delete record from one_ppc_pos_bad_data table
    # delete record from one_ppc_pos_bad_data table with division, store and upc
    When def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_pos_bad_data where division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * sql_utility.closeDbConnection(sql_server_session)

  @select_pos_bad_data
  Scenario: select record from one_ppc_pos_bad_data table
    # select record from one_ppc_pos_bad_data table with division, store and upc
    When def pos_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_pos_bad_data where division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "' order by created_ts desc;")
    And def pos_bad_data_row = get[0] pos_bad_data_list[0:]
    And karate.log(pos_bad_data_row)
    * sql_utility.closeDbConnection(sql_server_session)

  @delete_linked_offer_bad_data
  Scenario: delete record from one_ppc_linked_offer_bad_data table
    # delete record from one_ppc_linked_offer_bad_data table with division, store and upc
    When def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division + "';")
    * sql_utility.closeDbConnection(sql_server_session)

  @select_linked_offer_bad_data
  Scenario: select record from one_ppc_linked_offer_bad_data table
    # select record from one_ppc_linked_offer_bad_data table with division and linked_offer_cd
    When def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division + "' order by created_ts desc;")
    And def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]
    And karate.log(linked_offer_bad_data_row)
    * sql_utility.closeDbConnection(sql_server_session)

  @delete_epc_bad_data
  Scenario: delete record from one_ppc_epc_bad_data table
    # delete record from one_ppc_epc_bad_data table with division, store and upc
    When def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  @select_epc_bad_data
  Scenario: select record from one_ppc_epc_bad_data table
    # select record from one_ppc_epc_bad_data table with division, store, upc and source
    When def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "'and event_source_txt = '" + source + "';")
    And def spa_bad_data_row = get[0] spa_bad_data_list[0:]
    And karate.log(spa_bad_data_row)