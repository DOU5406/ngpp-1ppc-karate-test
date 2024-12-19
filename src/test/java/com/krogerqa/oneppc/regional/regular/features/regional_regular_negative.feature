Feature: Negative test cases for Regional Regular
  Background:
    * configure ssl = true
    * def sql_utility = Java.type('com.krogerqa.oneppc.utils.SqlUtility')
    * def sql_server_session = sql_utility.getSqlConnection( microsoft_sql_db_url, microsoft_sql_db_user,  microsoft_sql_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event              | upc                | clusterCode      | regularPrice | quantity   |  effectiveDate       | weightFlag
      | 'REGIONAL_REGULAR' | '12345'            | '42352'          | 1.15         | 1          | '12/12/2024'         | 'Y'
      | 'REGIONAL_REGULAR' | ''                 | '42352'          | 2.25         | 1          | '12/13/2024'         | 'Y'
      | 'REGIONAL_REGULAR' | '1812202400000'    | '52'             | 21.35        | 1          | '12/14/2024'         | 'Y'
      | 'REGIONAL_REGULAR' | '1812202400001'    | 'a'              | 21.95        | 1          | '12/15/2024'         | 'Y'
      | 'REGIONAL_REGULAR' | '1812202400002'    | '42352'          | 0            | 1          | '12/16/2024'         | 'Y'
      | 'REGIONAL_REGULAR' | '1812202400003'    | '42352'          | -21.95       | 1          | '12/17/2024'         | 'Y'

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads

  @regression
  Scenario: Validate Regional Regular UPC less than 13 digits goes to bad data
    * def upc = payloads_array[0].upc
    * def clusterCode = payloads_array[0].clusterCode

    #Cleaning out the existing data in one_ppc_pos_bad_data
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "';")

     #Produce REGIONAL_REGULAR in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[0])

    #Validate store_prices record in table
    * def pos_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "' order by created_ts desc;")
    * def pos_bad_data_row = get[0] pos_bad_data_list[0:]
    * print pos_bad_data_row

    Then match pos_bad_data_row.item_id == upc
    * def actual_created_ts = parser.parseDate(pos_bad_data_row.created_ts, "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.error_message == "REGIONAL_REGULAR_VALIDATION_EXCEPTION: 'ITEM_ID_INVALID_LENGTH'"
    And match pos_bad_data_row.event_guid == payloads_array[0].eventHeader.id
    And match pos_bad_data_row.event_type == payloads_array[0].eventHeader.type
    And match pos_bad_data_row.event_source == payloads_array[0].eventHeader.source
    And match pos_bad_data_row.cluster_code == clusterCode

  @regression
  Scenario: Validate Regional Regular UPC more than 13 digits goes to bad data
    * def upc = payloads_array[1].upc
    * def clusterCode = payloads_array[1].clusterCode

    #Cleaning out the existing data in one_ppc_pos_bad_data
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "';")

     #Produce REGIONAL_REGULAR in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[1])

    #Validate store_prices record in table
    * def pos_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "' order by created_ts desc;")
    * def pos_bad_data_row = get[0] pos_bad_data_list[0:]

    Then match pos_bad_data_row.item_id == upc
    * def actual_created_ts = parser.parseDate(pos_bad_data_row.created_ts, "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.error_message == "REGIONAL_REGULAR_VALIDATION_EXCEPTION: 'ITEM_ID_NOT_NUMERIC,ITEM_ID_INVALID_LENGTH'"
    And match pos_bad_data_row.event_guid == payloads_array[0].eventHeader.id
    And match pos_bad_data_row.event_type == payloads_array[0].eventHeader.type
    And match pos_bad_data_row.event_source == payloads_array[0].eventHeader.source
    And match pos_bad_data_row.cluster_code == clusterCode

  @regression
  Scenario: Validate Regional Regular Cluster Code less than 5 digits goes to bad data
    * def upc = payloads_array[2].upc
    * def clusterCode = payloads_array[2].clusterCode

    #Cleaning out the existing data in one_ppc_pos_bad_data
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "';")

     #Produce REGIONAL_REGULAR in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[2])

    #Validate store_prices record in table
    * def pos_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "' order by created_ts desc;")
    * def pos_bad_data_row = get[0] pos_bad_data_list[0:]

    Then match pos_bad_data_row.item_id == upc
    * def actual_created_ts = parser.parseDate(pos_bad_data_row.created_ts, "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.error_message == "REGIONAL_REGULAR_VALIDATION_EXCEPTION: 'CLUSTER_CODE_INVALID_LENGTH'"
    And match pos_bad_data_row.event_guid == payloads_array[0].eventHeader.id
    And match pos_bad_data_row.event_type == payloads_array[0].eventHeader.type
    And match pos_bad_data_row.event_source == payloads_array[0].eventHeader.source
    And match pos_bad_data_row.cluster_code == clusterCode

  @regression
  Scenario: Validate Regional Regular Cluster Code is not numeric
    * def upc = payloads_array[3].upc
    * def clusterCode = payloads_array[3].clusterCode

    #Cleaning out the existing data in one_ppc_pos_bad_data
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "';")

     #Produce REGIONAL_REGULAR in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[3])

    #Validate store_prices record in table
    * def pos_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "' order by created_ts desc;")
    * def pos_bad_data_row = get[0] pos_bad_data_list[0:]

    Then match pos_bad_data_row.item_id == upc
    * def actual_created_ts = parser.parseDate(pos_bad_data_row.created_ts, "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.error_message == "REGIONAL_REGULAR_VALIDATION_EXCEPTION: 'CLUSTER_CODE_NOT_NUMERIC,CLUSTER_CODE_INVALID_LENGTH'"
    And match pos_bad_data_row.event_guid == payloads_array[0].eventHeader.id
    And match pos_bad_data_row.event_type == payloads_array[0].eventHeader.type
    And match pos_bad_data_row.event_source == payloads_array[0].eventHeader.source
    And match pos_bad_data_row.cluster_code == clusterCode

  @regression
  Scenario: Validate Regional Regular message with price Zero goes to bad data
    * def upc = payloads_array[4].upc
    * def clusterCode = payloads_array[4].clusterCode

    #Cleaning out the existing data in one_ppc_pos_bad_data
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "';")

     #Produce REGIONAL_REGULAR in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[4])

    #Validate store_prices record in table
    * def pos_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "' order by created_ts desc;")
    * def pos_bad_data_row = get[0] pos_bad_data_list[0:]
    * print pos_bad_data_row

    Then match pos_bad_data_row.item_id == upc
    * def actual_created_ts = parser.parseDate(pos_bad_data_row.created_ts, "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.error_message == "REGIONAL_REGULAR_VALIDATION_EXCEPTION: 'REGULAR_PRICE_NOT_GT_0,QUANTITY_NOT_GT_0'"
    And match pos_bad_data_row.event_guid == payloads_array[0].eventHeader.id
    And match pos_bad_data_row.event_type == payloads_array[0].eventHeader.type
    And match pos_bad_data_row.event_source == payloads_array[0].eventHeader.source
    And match pos_bad_data_row.cluster_code == clusterCode

  @regression
  Scenario: Validate Regional Regular message with Quantity Zero goes to bad data
    * def upc = payloads_array[5].upc
    * def clusterCode = payloads_array[5].clusterCode

    #Cleaning out the existing data in one_ppc_pos_bad_data
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "';")

     #Produce REGIONAL_REGULAR in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[5])

    #Validate store_prices record in table
    * def pos_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.ONE_PPC_REGIONAL_REGULAR_BAD_DATA where item_id = '" + upc + "' and cluster_code = '" + clusterCode + "' order by created_ts desc;")
    * def pos_bad_data_row = get[0] pos_bad_data_list[0:]

    Then match pos_bad_data_row.item_id == upc
    * def actual_created_ts = parser.parseDate(pos_bad_data_row.created_ts, "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.error_message == "REGIONAL_REGULAR_VALIDATION_EXCEPTION: 'REGULAR_PRICE_NOT_GT_0,QUANTITY_NOT_GT_0'"
    And match pos_bad_data_row.event_guid == payloads_array[0].eventHeader.id
    And match pos_bad_data_row.event_type == payloads_array[0].eventHeader.type
    And match pos_bad_data_row.event_source == payloads_array[0].eventHeader.source
    And match pos_bad_data_row.cluster_code == clusterCode