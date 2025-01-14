Feature: non posh consumer

  Background:
    * configure ssl = true
    * def sql_utility = Java.type('com.krogerqa.oneppc.utils.SqlUtility')
    * def sql_server_session = sql_utility.getSqlConnection( microsoft_sql_db_url, microsoft_sql_db_user,  microsoft_sql_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                     | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | '01'     | '00383' | 7.99  | 1        | ''              | ''        | '2025-01-07T09:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014123' | '00383' | 10.19 | 1        | '0010000031960' | '31960'   | '2025-01-08T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '003'   | 10.89 | 1        | '0010000010408' | '10408'   | '2025-01-09T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 10.89 | 1        | '0010000010408' | '10408'   | '2025-01-09T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 7.00  | 1        | '0010000010408' | '10408'   | '2025-01-06T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 15.00 | 0        | ''              | ''        | '2025-01-05T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'    | '00383' | 19.00 | 1        | '1234'          | '1234'    | '2025-01-04T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '01'     | '00383' | 7.99  | 1        | ''              | ''        | '2025-01-07T09:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014123' | '00383' | 10.19 | 1        | '0010000031960' | '31960'   | '2025-01-08T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '003'   | 10.19 | 1        | '0010000031960' | '31960'   | '2025-01-08T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 10.89 | 1        | '0010000010408' | '10408'   | '2025-01-09T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 7.00  | 1        | '0010000010408' | '10408'   | '2025-01-06T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 15.00 | 0        | ''              | ''        | '2025-01-05T10:50:59.215Z' |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'    | '00383' | 19.00 | 1        | '1234'          | '1234'    | '2025-01-04T10:50:59.215Z' |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads

  @spa @regression
  Scenario: spa_net_value_create goes to bad for division less than 3 digits
    * def upc = "1117771126750"
    * payloads_array[0].jsonPayload.itemId[0] = upc
    * def division = payloads_array[0].jsonPayload.division
    * def store = payloads_array[0].jsonPayload.store
    * def payloadType = payloads_array[0].type
    * def regularNfor = payloads_array[0].jsonPayload.quantity
    * def regularPrice = payloads_array[0].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[0])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1003 : INVALID DIVISION"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == ""
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[0].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_create goes to bad for division more than 3 digits
    * def upc = "1117771126751"
    * payloads_array[1].jsonPayload.itemId[0] = upc
    * def division = payloads_array[1].jsonPayload.division
    * def store = payloads_array[1].jsonPayload.store
    * def payloadType = payloads_array[1].type
    * def regularNfor = payloads_array[1].jsonPayload.quantity
    * def regularPrice = payloads_array[1].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[1])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1003 : INVALID DIVISION"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[1].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[1].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_create goes to bad for store less than 5 digits
    * def upc = "1117771126752"
    * payloads_array[2].jsonPayload.itemId[0] = upc
    * def division = payloads_array[2].jsonPayload.division
    * def store = payloads_array[2].jsonPayload.store
    * def payloadType = payloads_array[2].type
    * def regularNfor = payloads_array[2].jsonPayload.quantity
    * def regularPrice = payloads_array[2].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[2])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1002 : INVALID STORE"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[2].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[2].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_create goes to bad for UPC less than 13 digits
    * def upc = "1126753"
    * payloads_array[3].jsonPayload.itemId[0] = upc
    * def division = payloads_array[3].jsonPayload.division
    * def store = payloads_array[3].jsonPayload.store
    * def payloadType = payloads_array[3].type
    * def regularNfor = payloads_array[3].jsonPayload.quantity
    * def regularPrice = payloads_array[3].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[3])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1001 : INVALID ITEM ID"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[3].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[3].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_create goes to bad for UPC more than 13 digits
    * def upc = "112675311267531126753"
    * payloads_array[4].jsonPayload.itemId[0] = upc
    * def division = payloads_array[4].jsonPayload.division
    * def store = payloads_array[4].jsonPayload.store
    * def payloadType = payloads_array[4].type
    * def regularNfor = payloads_array[4].jsonPayload.quantity
    * def regularPrice = payloads_array[4].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[4])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1001 : INVALID ITEM ID"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[4].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[4].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_create goes to bad for quantity equal to 0
    * def upc = "1117771126754"
    * payloads_array[5].jsonPayload.itemId[0] = upc
    * def division = payloads_array[5].jsonPayload.division
    * def store = payloads_array[5].jsonPayload.store
    * def payloadType = payloads_array[5].type
    * def regularNfor = payloads_array[5].jsonPayload.quantity
    * def regularPrice = payloads_array[5].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[5])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1010 : REGULAR NFOR IS NULL OR LESS THAN ONE"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == ""
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[5].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_create goes to bad for an invalid LinkedOffer
    * def upc = "1117771126755"
    * payloads_array[6].jsonPayload.itemId[0] = upc
    * def division = payloads_array[6].jsonPayload.division
    * def store = payloads_array[6].jsonPayload.store
    * def payloadType = payloads_array[6].type
    * def regularNfor = payloads_array[6].jsonPayload.quantity
    * def regularPrice = payloads_array[6].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[6])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1015 : INVALID LINKED OFFER CODE"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[6].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[6].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_modify goes to bad for division less than 3 digits
    * def upc = "2227771126750"
    * payloads_array[7].jsonPayload.itemId[0] = upc
    * def division = payloads_array[7].jsonPayload.division
    * def store = payloads_array[7].jsonPayload.store
    * def payloadType = payloads_array[7].type
    * def regularNfor = payloads_array[7].jsonPayload.quantity
    * def regularPrice = payloads_array[7].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[7])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1003 : INVALID DIVISION"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == ""
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[7].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_modify goes to bad for division more than 3 digits
    * def upc = "2227771126751"
    * payloads_array[8].jsonPayload.itemId[0] = upc
    * def division = payloads_array[8].jsonPayload.division
    * def store = payloads_array[8].jsonPayload.store
    * def payloadType = payloads_array[8].type
    * def regularNfor = payloads_array[8].jsonPayload.quantity
    * def regularPrice = payloads_array[8].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[8])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1003 : INVALID DIVISION"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[8].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[8].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_modify goes to bad for store less than 5 digits
    * def upc = "2227771126752"
    * payloads_array[9].jsonPayload.itemId[0] = upc
    * def division = payloads_array[9].jsonPayload.division
    * def store = payloads_array[9].jsonPayload.store
    * def payloadType = payloads_array[9].type
    * def regularNfor = payloads_array[9].jsonPayload.quantity
    * def regularPrice = payloads_array[9].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[9])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1002 : INVALID STORE"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[9].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[9].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_modify goes to bad for UPC less than 13 digits
    * def upc = "2226753"
    * payloads_array[10].jsonPayload.itemId[0] = upc
    * def division = payloads_array[10].jsonPayload.division
    * def store = payloads_array[10].jsonPayload.store
    * def payloadType = payloads_array[10].type
    * def regularNfor = payloads_array[10].jsonPayload.quantity
    * def regularPrice = payloads_array[10].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[10])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1001 : INVALID ITEM ID"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[10].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[10].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_modify goes to bad for UPC more than 13 digits
    * def upc = "222675311267531126753"
    * payloads_array[11].jsonPayload.itemId[0] = upc
    * def division = payloads_array[11].jsonPayload.division
    * def store = payloads_array[11].jsonPayload.store
    * def payloadType = payloads_array[11].type
    * def regularNfor = payloads_array[11].jsonPayload.quantity
    * def regularPrice = payloads_array[11].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[11])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1001 : INVALID ITEM ID"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[11].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[11].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_modify goes to bad for quantity equal to 0
    * def upc = "2227771126754"
    * payloads_array[12].jsonPayload.itemId[0] = upc
    * def division = payloads_array[12].jsonPayload.division
    * def store = payloads_array[12].jsonPayload.store
    * def payloadType = payloads_array[12].type
    * def regularNfor = payloads_array[12].jsonPayload.quantity
    * def regularPrice = payloads_array[12].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[12])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1010 : REGULAR NFOR IS NULL OR LESS THAN ONE"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == ""
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[12].jsonPayload.timestamp

  @spa @regression
  Scenario: spa_net_value_modify goes to bad for an invalid LinkedOffer
    * def upc = "2227771126755"
    * payloads_array[13].jsonPayload.itemId[0] = upc
    * def division = payloads_array[13].jsonPayload.division
    * def store = payloads_array[13].jsonPayload.store
    * def payloadType = payloads_array[13].type
    * def regularNfor = payloads_array[13].jsonPayload.quantity
    * def regularPrice = payloads_array[13].jsonPayload.price

  #Cleaning out the existing data in one_ppc_pos_bad_data
    * def spa_bad_data_rs_delete = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

  #Produce SPA_EPC_NETVALUE_CREATE
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', payloads_array[13])

  #Validate EPC Bad DAta record in table
    * testUtility.sleep(1)
    * def spa_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_epc_bad_data where event_source_txt = 'SPA' and division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")
    * def spa_bad_data_row = get[0] spa_bad_data_list[0:]

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1015 : INVALID LINKED OFFER CODE"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == payloads_array[13].jsonPayload.linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == payloads_array[13].jsonPayload.timestamp





