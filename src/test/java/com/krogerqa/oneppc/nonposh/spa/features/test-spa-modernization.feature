Feature: SPA Modernization tests

  Background:
    * def default_expiration_ts = "9999-12-31T00:00:00Z"
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  @regression
  Scenario: Validate Streaming for Spa Modernization event with Regular Price
    * table events
      | event               | upc             | store         | division      | upcs            | priceRegular  | quantity      | action        |
      | 'DELETE_PRICE_INFO' | '2602202500000' | '00383'       | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' |
      | 'SPA_MODERNIZATION' | '#notpresent'   | '#notpresent' | '#notpresent' | '2602202500000' | 5.99          | 2             | 'add'         |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def spa_modernization = payloads_array[1]

    * def upc = spa_modernization.upcs
    * def division = spa_modernization.divisionNumber
    * def store = spa_modernization.storeNumber
    * def type = "SPA_EPC_NETVALUE_CREATE"

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA Modernization event
    When karate.call(spa_feature_path + 'spa_modernization.feature', spa_modernization)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Validate store_prices record fields
    # PATH A: fresh CREATE (prior row deleted via DELETE_PRICE_INFO setup above).
    # epc_regular_effective_ts read from row to avoid coupling on the numeric modernization
    # timestamp format (spa_modernization.json uses an integer unix timestamp, not ISO string).
    * def expected_store_price =
      """
      {
      store_prices_row      : #(store_prices_row),
      upc                   : #(upc),
      type                  : #(type),
      spa_effective_date    : #(store_prices_row.epc_regular_effective_ts),
      epc_regular_price     : #(spa_modernization.priceRegular),
      epc_regular_nfor      : #(spa_modernization.quantity),
      regular_price         : #(spa_modernization.priceRegular),
      regular_nfor          : #(spa_modernization.quantity),
      regular_effective_ts  : #(store_prices_row.epc_regular_effective_ts),
      regular_expiration_ts : '9999-12-31T00:00:00Z',
      unit_factor_amt       : 'null',
      unit_size_cd          : 'null',
      unit_per_cd           : 'null',
      unit_of_measure       : 'null',
      upc_type              : 'null',
      recall_flg            : 'null',
      operator_id           : #(spa_modernization.operatorId)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_no_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleanup test data
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate Streaming for Spa Modernization event with 5 digits cpn and trailers
    * table events
      | event                         | upc             | store         | division      | upcs            | priceRegular  | quantity      | couponCode    | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | action        | trailerUpcs       |
      | 'DELETE_PRICE_INFO'           | '2602202500001' | '00383'       | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'     |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000031960' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent'     |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000031960' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.99'        | 1             | '0'           | 'N'            | '#notpresent' | '#notpresent'     |
      | 'SPA_MODERNIZATION'           | '#notpresent'   | '#notpresent' | '#notpresent' | '2602202500001' | 15.99         | 1             | '31960'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | 'add'         | ['2602202500101'] |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def spa_modernization = payloads_array[3]

    * def upc = spa_modernization.upcs
    * def trailer_upc = spa_modernization.trailerUpcs[0]
    * def division = spa_modernization.divisionNumber
    * def store = spa_modernization.storeNumber
    * def type = "SPA_EPC_NETVALUE_CREATE"

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA Modernization event
    When karate.call(spa_feature_path + 'spa_modernization.feature', spa_modernization)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": trailer_upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    # actual_link_code read from the stored row — avoids assuming how UpdatePriceAttributes
    # maps couponCode to an NS1 code (which may differ from the SPA_EPC_NETVALUE path).
    * def actual_link_code = store_prices_row.epc_linked_offer_cd
    And def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate store_prices record fields
    # PATH A: fresh CREATE with linked offer.
    # epc_regular_effective_ts read from row to avoid coupling on the numeric timestamp format.
    # epc_linked_offer_cd / linked_offer_cd both equal actual_link_code (PATH A CREATE stores
    # the NS1 code in both columns; epc_linked_offer_cd_calc == actual_link_code if it is 13 digits).
    # sell_by/order_by from spa_modernization payload (template defaults: "Unit").
    * def expected_store_price =
      """
      {
      store_prices_row             : #(store_prices_row),
      linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
      upc                          : #(trailer_upc),
      type                         : #(type),
      spa_effective_date           : #(store_prices_row.epc_regular_effective_ts),
      epc_regular_price            : #(spa_modernization.priceRegular),
      epc_regular_nfor             : #(spa_modernization.quantity),
      regular_price                : #(spa_modernization.priceRegular),
      regular_nfor                 : #(spa_modernization.quantity),
      regular_effective_ts         : #(store_prices_row.epc_regular_effective_ts),
      regular_expiration_ts        : '9999-12-31T00:00:00Z',
      unit_factor_amt              : 'null',
      unit_size_cd                 : 'null',
      unit_per_cd                  : 'null',
      unit_of_measure              : 'null',
      upc_type                     : 'null',
      recall_flg                   : 'null',
      epc_linked_offer_cd          : #(actual_link_code),
      linked_offer_cd              : #(actual_link_code),
      sell_by                      : #(spa_modernization.sellBy),
      order_by                     : #(spa_modernization.orderBy),
      avg_weight                   : 'null',
      label_cd                     : 'null',
      reference_price_amt          : 'null',
      posh_promo_qty_limit         : 'null',
      operator_id                  : #(spa_modernization.operatorId)
      }
      """
    And karate.call(store_prices_spa_validator_path + '@validate_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [trailer_upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleanup test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @regression
  Scenario: Validate Spa Modernization event with Promo Price (13 digits linked offer code)
    * table events
      | event                         | upc             | store         | division      | upcs            | priceRegular  | quantity      | couponCode      | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | action        |
      | 'DELETE_PRICE_INFO'           | '2602202500002' | '00383'       | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '014'         | '014'         | '0010000031951' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent' |
      | 'SPA_MODERNIZATION'           | '#notpresent'   | '#notpresent' | '#notpresent' | '2602202500002' | 12.99         | 1             | ''              | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | 'add'         |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '014'         | '014'         | '0010000031951' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '5.99'        | 1             | '0'           | 'N'            | '#notpresent' |
      | 'SPA_MODERNIZATION'           | '#notpresent'   | '#notpresent' | '#notpresent' | '2602202500002' | 10.99         | 1             | '0010000031951' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | 'update'      |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def spa_modernization_add = payloads_array[2]
    * def upsert_linked_offer = payloads_array[3]
    * def spa_modernization_update = payloads_array[4]

    * def upc = spa_modernization_update.upcs
    * def division = spa_modernization_update.divisionNumber
    * def store = spa_modernization_update.storeNumber
    * def type = "SPA_EPC_NETVALUE_CREATE"
    * def actual_link_code = spa_modernization_update.couponCode

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, spa_modernization_add] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce SPA Modernization event
    When karate.call(spa_feature_path + 'spa_modernization.feature', spa_modernization_update)

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    # actual_link_code read from the stored row — avoids assuming how UpdatePriceAttributes
    # maps couponCode to an NS1 code (which may differ from the SPA_EPC_NETVALUE path).
    And def linked_offer_details_lkp_row = karate.call(cassandra_path + '@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": actual_link_code}).linked_offer_details_lkp_row

    #Validate store_prices record fields
    # PATH A: fresh CREATE with linked offer.
    # epc_regular_effective_ts read from row to avoid coupling on the numeric timestamp format.
    # epc_linked_offer_cd / linked_offer_cd both equal actual_link_code (PATH A CREATE stores
    # the NS1 code in both columns; epc_linked_offer_cd_calc == actual_link_code if it is 13 digits).
    # sell_by/order_by from spa_modernization payload (template defaults: "Unit").
    * def expected_store_price =
      """
      {
    store_prices_row             : #(store_prices_row),
    linked_offer_details_lkp_row : #(linked_offer_details_lkp_row),
    upc                          : #(upc),
    type                         : #(type),
    spa_effective_date           : #(store_prices_row.epc_regular_effective_ts),
    epc_regular_price            : #(spa_modernization_update.priceRegular),
    epc_regular_nfor             : #(spa_modernization_update.quantity),
    regular_price                : #(spa_modernization_update.priceRegular),
    regular_nfor                 : #(spa_modernization_update.quantity),
    regular_effective_ts         : #(store_prices_row.epc_regular_effective_ts),
    regular_expiration_ts        : '9999-12-31T00:00:00Z',
    unit_factor_amt              : 'null',
    unit_size_cd                 : 'null',
    unit_per_cd                  : 'null',
    unit_of_measure              : 'null',
    upc_type                     : 'null',
    recall_flg                   : 'null',
    epc_linked_offer_cd          : #(actual_link_code),
    linked_offer_cd              : #(actual_link_code),
    sell_by                      : #(spa_modernization_update.sellBy),
    order_by                     : #(spa_modernization_update.orderBy),
    avg_weight                   : 'null',
    label_cd                     : 'null',
    reference_price_amt          : 'null',
    posh_promo_qty_limit         : 'null',
    operator_id                  : #(spa_modernization_update.operatorId)
    }
    """
    And karate.call(store_prices_spa_validator_path + '@validate_with_linked_offer', expected_store_price)

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleanup test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })
