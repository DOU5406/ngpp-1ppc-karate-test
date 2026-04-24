Feature: SPA Bad Data Scenarios

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  @regression
  Scenario: spa_net_value_create goes to bad for division less than 3 digits
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126753'] | '01'     | '00383' | 7.99  | 1        | ''       | ''        | '2025-01-07T09:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for division more than 3 digits
    * table events
      | event                     | itemId            | division   | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126751'] | '014123'   | '00383' | 10.19 | 1        | '0010000031960' | '31960'   | '2025-01-08T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

    Then match spa_bad_data_row.ITEM_ID == upc
    And match spa_bad_data_row.STORE_ID == store
    And match spa_bad_data_row.DIVISION_ID == division
    * def ACTUAL_CREATED_TS = parser.parseDate(spa_bad_data_row.CREATED_TS, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match ACTUAL_CREATED_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_SOURCE_TXT == "SPA"
    And match spa_bad_data_row.PROCESSING_FLG == "N"
    And match spa_bad_data_row.SEVERITY_STS == "null"
    And match spa_bad_data_row.EVENT_USER_ID == "Unknown"
    * def ACTUAL_EVENT_TS = parser.parseDate(spa_bad_data_row.EVENT_TS, "yyyy-MM-dd")
    And match ACTUAL_EVENT_TS == parser.getDate("yyyy-MM-dd", "UTC")
    And match spa_bad_data_row.EVENT_PUBLISHER_TXT == "1PPC-Data-Producer"
    And match spa_bad_data_row.EVENT_ENVIRONMENT_TXT == "stage"
    And match spa_bad_data_row.EVENT_TYPE_TXT == payloadType
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1003 : INVALID DIVISION"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for store less than 5 digits
    * table events
      | event                     | itemId            | division | store | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126752'] | '014'    | '003' | 10.89 | 1        | '0010000010408' | '10408'   | '2025-01-09T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for store grater than 5 digits
    * table events
      | event                     | itemId            | division | store    | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126753'] | '014'    | '000383' | 10.89 | 1        | '0010000010408' | '10408'   | '2025-01-09T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for UPC less than 13 digits
    * table events
      | event                     | itemId      | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1126753'] | '014'    | '00383' | 10.89 | 1        | '0010000010408' | '10408'   | '2025-01-09T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for UPC more than 13 digits
    * table events
      | event                     | itemId                    | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['112675311267531126753'] | '014'    | '00383' | 7.00  | 1        | '0010000010408' | '10408'   | '2025-01-06T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for non-numeric UPC
    * table events
      | event                     | itemId        | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['abcdefghi'] | '014'    | '00383' | 7.00  | 1        | '0010000010408' | '10408'   | '2025-01-06T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for quantity equal to 0
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126754'] | '014'    | '00383' | 15.00 | 0        | ''       | ''        | '2025-01-05T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for an invalid LinkedOffer
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126755'] | '014'    | '00383' | 19.00 | 1        | '1234'   | '1234'    | '2025-01-04T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for a negative
    * table events
      | event                     | itemId            | division | store   | price  | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126756'] | '014'    | '00383' | -19.00 | 1        | '0010000018608' | '18608'   | '2025-01-04T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1012 : REGULAR PRICE IS NULL OR LESS THAN OR EQUALS TO ZERO"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_create goes to bad for invalid timestamp format
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_CREATE' | ['1117771126757'] | '014'    | '00383' | 19.00 | 1        | '0010000018608' | '18608'   | '2025-01-04T10:50:59' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_create = payloads_array[0]
    * def upc = spa_epc_netvalue_create.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_create.jsonPayload.division
    * def store = spa_epc_netvalue_create.jsonPayload.store
    * def payloadType = spa_epc_netvalue_create.type
    * def regularNfor = spa_epc_netvalue_create.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_create.jsonPayload.price
    * def linkCode = spa_epc_netvalue_create.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_create.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_create)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_create)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.ERROR_MESSAGE_TXT == "C1009 : INVALID TIMESTAMP FORMAT"
    And match spa_bad_data_row.ERROR_CD == "2017"
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for division less than 3 digits
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['2227771126750'] | '01'     | '00383' | 7.99  | 1        | ''       | ''        | '2025-01-07T09:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for division more than 3 digits
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['2227771126751'] | '014123' | '00383' | 10.19 | 1        | '0010000031960' | '31960'   | '2025-01-08T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def linkCode = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for store less than 5 digits
    * table events
      | event                     | itemId            | division | store | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['2227771126752'] | '014'    | '003' | 10.19 | 1        | '0010000031960' | '31960'   | '2025-01-08T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def linkCode = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for store greater than 5 digits
    * table events
      | event                     | itemId            | division | store    | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['2227771126752'] | '014'    | '000383' | 10.19 | 1        | '0010000031960' | '31960'   | '2025-01-08T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def linkCode = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for UPC less than 13 digits
    * table events
      | event                     | itemId      | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['2226753'] | '014'    | '00383' | 10.89 | 1        | '0010000010408' | '10408'   | '2025-01-09T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def linkCode = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for UPC more than 13 digits
    * table events
      | event                     | itemId                    | division | store   | price | quantity | linkCode        | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['222675311267531126753'] | '014'    | '00383' | 7.00  | 1        | '0010000010408' | '10408'   | '2025-01-06T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def linkCode = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for quantity equal to 0
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['2227771126754'] | '014'    | '00383' | 15.00 | 0        | ''       | ''        | '2025-01-05T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

  @regression
  Scenario: spa_net_value_modify goes to bad for an invalid LinkedOffer
    * table events
      | event                     | itemId            | division | store   | price | quantity | linkCode | promoCode | timestamp                  |
      | 'SPA_EPC_NETVALUE_MODIFY' | ['2227771126755'] | '014'    | '00383' | 19.00 | 1        | '1234'   | '1234'    | '2025-01-04T10:50:59.215Z' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_epc_netvalue_modify = payloads_array[0]
    * def upc = spa_epc_netvalue_modify.jsonPayload.itemId[0]
    * def division = spa_epc_netvalue_modify.jsonPayload.division
    * def store = spa_epc_netvalue_modify.jsonPayload.store
    * def payloadType = spa_epc_netvalue_modify.type
    * def regularNfor = spa_epc_netvalue_modify.jsonPayload.quantity
    * def regularPrice = spa_epc_netvalue_modify.jsonPayload.price
    * def linkCode = spa_epc_netvalue_modify.jsonPayload.linkCode
    * def timestamp = spa_epc_netvalue_modify.jsonPayload.timestamp

    Given karate.log(spa_epc_netvalue_modify)

    # Cleaning out the existing data in one_ppc_pos_bad_data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call(spa_feature_path + 'spa.feature', spa_epc_netvalue_modify)

    #Validate EPC Bad Data record in table
    And def spa_bad_data_row = karate.call(msql_path + '@select_epc_bad_data', { division: division, store: store, upc: upc, source: "SPA" }).spa_bad_data_row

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
    And match spa_bad_data_row.LINKED_OFFER_CD == linkCode
    And match spa_bad_data_row.PROMO_EXPIRATION_TS == "null"
    And match spa_bad_data_row.PROMO_NFOR_CNT == "null"
    And match spa_bad_data_row.REGULAR_NFOR_CNT == regularNfor
    And match spa_bad_data_row.REGULAR_PRICE_AMT == regularPrice
    And match spa_bad_data_row.REAL_TM_PRICE_ADJUSTMENT_EFFECTIVE_TS == timestamp

    #Cleanup test data
    * karate.call(msql_path + '@delete_epc_bad_data', { division: division, store: store, upc: upc})
