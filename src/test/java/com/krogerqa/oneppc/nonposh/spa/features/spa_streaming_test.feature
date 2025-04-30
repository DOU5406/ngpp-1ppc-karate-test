Feature: non posh consumer

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                     | division      | store         | price         | quantity      | linkCode        | promoCode     | timestamp                  | regularPrice  | regularNFor   | referencePriceAmt | loyaltyFlag   | labelCode     | upcs            | priceRegular  | quantity      | couponCode    | labelCode     | effDate                            |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'         | '00383'       | 7.99          | 1             | ''              | ''            | '2025-02-07T09:50:59.123Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'         | '00383'       | 10.19         | 1             | '0010000031960' | '31960'       | '2025-02-08T10:52:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'         | '00383'       | 10.89         | 1             | '0010000010408' | '10408'       | '2025-02-09T10:53:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'UPSERT_PRICE_INFO'       | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'              | 19.10         | 2             | 15.00             | 'L'           | 'null'        | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | parser.getDate("MM/dd/yyyy","UTC") |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'         | '00383'       | 7.00          | 1             | '0010000010408' | '10408'       | '2025-02-09T10:55:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'         | '00383'       | 15.00         | 1             | ''              | ''            | '2025-02-09T10:56:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'         | '00383'       | 19.00         | 1             | '0010000031970' | '31970'       | '2025-02-09T10:57:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'         | '00383'       | 9.99          | 1             | ''              | ''            | '2025-02-14T09:58:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_EPC_NETVALUE_CREATE' | '014'         | '00383'       | 11.19         | 2             | ''              | '31960'       | '2025-02-13T10:59:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'         | '00383'       | 8.99          | 2             | '0010000031960' | '31960'       | '2025-02-13T09:41:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'UPSERT_PRICE_INFO'       | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'              | 12.10         | 1             | 11.50             | 'L'           | 'null'        | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | 'L'           | parser.getDate("MM/dd/yyyy","UTC") |
      | 'SPA_EPC_NETVALUE_MODIFY' | '014'         | '00383'       | 9.99          | 1             | '0010000016103' | '16103'       | '2025-02-14T09:43:59.215Z' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_MODERNIZATION'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'              | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '2602202500000' | 5.99          | 2             | '#notpresent' | '#notpresent' | '#notpresent'                      |
      | 'SPA_MODERNIZATION'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'              | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '2602202500001' | 15.99         | 1             | '31960'       | '#notpresent' | '#notpresent'                      |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @regression
  Scenario: Validate Streaming for spa_net_value_create events with regular retail
    #Define initial Data
    * def upc = "2002202500000"
    * payloads_array[0].jsonPayload.itemId[0] = upc
    * def spa_net_value_create = payloads_array[0]
    * def division = spa_net_value_create.jsonPayload.division
    * def store = spa_net_value_create.jsonPayload.store
    * def type = spa_net_value_create.type
    * def actual_spa_effective_date = spa_net_value_create.jsonPayload.timestamp

    Given karate.log(payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    Given karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate Streaming for spa_net_value_create events with Percent Off Promotion
     #Define initial Data
    * def upc = "2002202500001"
    * payloads_array[1].jsonPayload.itemId[0] = upc
    * def spa_net_value_create = payloads_array[1]
    * def division = spa_net_value_create.jsonPayload.division
    * def store = spa_net_value_create.jsonPayload.store
    * def type = spa_net_value_create.type
    * def actual_spa_effective_date = spa_net_value_create.jsonPayload.timestamp

    Given karate.log(payloads_array[1])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    Given karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate Streaming for spa_net_value_create events with Net Value Promotion
     #Define initial Data
    * def upc = "2002202500002"
    * payloads_array[2].jsonPayload.itemId[0] = upc
    * def spa_net_value_create = payloads_array[2]
    * def division = spa_net_value_create.jsonPayload.division
    * def store = spa_net_value_create.jsonPayload.store
    * def type = spa_net_value_create.type
    * def actual_spa_effective_date = spa_net_value_create.jsonPayload.timestamp

    Given karate.log(payloads_array[2])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    Given karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate Streaming for spa_net_value_create events over a upsert_price_info for item on regular retail
     #Define initial Data
    * def upc = "2002202500003"
    * payloads_array[4].jsonPayload.itemId[0] = upc
    * def spa_net_value_create = payloads_array[4]
    * payloads_array[3].upc = upc
    * def upsert_price_info = payloads_array[3]
    * def division = spa_net_value_create.jsonPayload.division
    * def store = spa_net_value_create.jsonPayload.store
    * def type = spa_net_value_create.type
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def actual_spa_effective_date = spa_net_value_create.jsonPayload.timestamp

    Given karate.log(payloads_array[3])
    And karate.log(payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce UPSERT_PRICE_INFO
    Given karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', upsert_price_info)

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce SPA_EPC_NETVALUE_CREATE
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate Streaming for spa_net_value_create events Promo retail over a spa_net_value_create a regular retail get updated
     #Define initial Data
    * def upc = "2002202500004"
    * payloads_array[5].jsonPayload.itemId[0] = upc
    * def spa_net_value_create = payloads_array[5]
    * payloads_array[6].jsonPayload.itemId[0] = upc
    * def spa_net_value_create2 = payloads_array[6]
    * def division = spa_net_value_create.jsonPayload.division
    * def store = spa_net_value_create.jsonPayload.store
    * def type = spa_net_value_create.type
    * def actual_spa_effective_date = spa_net_value_create.jsonPayload.timestamp
    * def coupon = spa_net_value_create2.jsonPayload.linkCode

    Given karate.log(payloads_array[5])
    And karate.log(payloads_array[6])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_CREATE first
    Given karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_create)

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "SPA_EPC_NETVALUE_CREATE"})

    #Produce SPA_EPC_NETVALUE_CREATE Second One
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_create2)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_event_and_epc_type', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE", "epc_type_txt": "INSERT_LINKED_OFFER"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type, coupon]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: spa_net_value_modify events for item on regular retail when prices does not exists
    #Define initial Data
    * def upc = "2002202500005"
    * payloads_array[7].jsonPayload.itemId[0] = upc
    * def spa_net_value_modify = payloads_array[7]
    * def division = spa_net_value_modify.jsonPayload.division
    * def store = spa_net_value_modify.jsonPayload.store
    * def type = spa_net_value_modify.type
    * def actual_spa_effective_date = spa_net_value_modify.jsonPayload.timestamp

    Given karate.log(payloads_array[7])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_MODIFY
    Given karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_modify)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_MODIFY"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: spa_net_value_modify events over a spa_net_value_create item on regular retail
    #Define initial Data
    * def upc = "2002202500006"
    * payloads_array[9].jsonPayload.itemId[0] = upc
    * def spa_net_value_modify = payloads_array[9]
    * payloads_array[8].jsonPayload.itemId[0] = upc
    * def spa_net_value_create = payloads_array[8]
    * def division = spa_net_value_modify.jsonPayload.division
    * def store = spa_net_value_modify.jsonPayload.store
    * def type = spa_net_value_modify.type
    * def actual_spa_effective_date = spa_net_value_modify.jsonPayload.timestamp

    Given karate.log(payloads_array[8])
    And karate.log(payloads_array[9])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_CREATE
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_create)

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "SPA_EPC_NETVALUE_CREATE"})

    #Produce SPA_EPC_NETVALUE_MODIFY
    When def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_modify)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_MODIFY"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: spa_net_value_modify events over a upsert_price_info item on regular retail
    #Define initial Data
    * def upc = "2002202500007"
    * payloads_array[11].jsonPayload.itemId[0] = upc
    * def spa_net_value_modify = payloads_array[11]
    * payloads_array[10].upc = upc
    * def upsert_price_info = payloads_array[10]
    * def division = spa_net_value_modify.jsonPayload.division
    * def store = spa_net_value_modify.jsonPayload.store
    * def type = spa_net_value_modify.type
    * def actual_spa_effective_date = spa_net_value_modify.jsonPayload.timestamp

    Given karate.log(payloads_array[10])
    And karate.log(payloads_array[11])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce UPSERT_PRICE_INFO
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', upsert_price_info)

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce SPA_EPC_NETVALUE_MODIFY
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa.feature', spa_net_value_modify)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_MODIFY"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate Streaming for Spa Modernization event with Regular Price
    #Define initial Data
    * def spa_net_value_create = payloads_array[12]
    * def upc = spa_net_value_create.upcs
    * def division = spa_net_value_create.divisionNumber
    * def store = spa_net_value_create.storeNumber
    * def type = "SPA_EPC_NETVALUE_CREATE"

    Given karate.log(payloads_array[12])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_store_prices', {"facility_id": facility_id, "item_id": upc})

    #Produce SPA_EPC_NETVALUE_CREATE (SPA_Modernization)
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa_modernization.feature', spa_net_value_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

  @regression
  Scenario: Validate Streaming for Spa Modernization event with Promo Price
    #Define initial Data
    * def spa_net_value_create = payloads_array[13]
    * def upc = spa_net_value_create.upcs
    * def division = spa_net_value_create.divisionNumber
    * def store = spa_net_value_create.storeNumber
    * def type = "SPA_EPC_NETVALUE_CREATE"

    Given karate.log(payloads_array[13])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA_EPC_NETVALUE_CREATE (SPA_Modernization)
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa_modernization.feature', spa_net_value_create)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})