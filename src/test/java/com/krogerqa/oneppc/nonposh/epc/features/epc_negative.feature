Feature: Negative test cases for EPC
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                               | upc             | division      | store         | regularPrice | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate  | effDate       | itemId           | linkedOffer     | percentOffItems | centsOffAmount | timestamp                  |
      | 'UPSERT_PRICE_INFO'                 | '2024110500000' | '#notpresent' | '#notpresent' | 10.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PERCENTOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500000'  | '0010000018372' | '0.50'          | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500001' | '#notpresent' | '#notpresent' | 15.70        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500001'  | '0010000089898' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500002' | '#notpresent' | '#notpresent' | 15.70        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500002'  | '0060000019358' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_CENTSOFF_BY_LINKED_OFFER'   | '#notpresent'   | '014'         | '004067'      | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '0060000019358' | '#notpresent'   |  0.9           | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500003' | '#notpresent' | '#notpresent' | 22.95        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR'                    | '#notpresent'   | '014'         | '00406'       | -19.50       | 2             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500003'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500004' | '#notpresent' | '#notpresent' | 10.75        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | 7.25          | -1            | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2024-12-31'         | '#notpresent' | '2024110500004'  | '17208'         | '#notpresent'   | '#notpresent'  | "2024-10-20T09:50:59.215Z" |
      | 'UPSERT_PRICE_INFO'                 | '2024110500005' | '#notpresent' | '#notpresent' | 25.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500005'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR_BY_LINKED_OFFER'    | '#notpresent'   | '014'         | '00406'       | 52.00        | -2            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500005'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500006' | '#notpresent' | '#notpresent' | 12.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500006'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE'  | '#notpresent'   | '014'         | '00406'       | 'null'       | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500006'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500007' | '#notpresent' | '#notpresent' | 12.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500007'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'DELETE_PROMO'                      | '#notpresent'   | '014'         | 'null'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500007'  | '00100000'      | '#notpresent'   | '#notpresent'  | '#notpresent'              |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @regression
  Scenario: Validate 'INSERT_PERCENTOFF_BY_LINKED_OFFER' is not applied if 'INSERT_LINKED_OFFER' event not sent first
    * def upc = '2024110500000'
    * def division = payloads_array[0].division
    * def store = payloads_array[0].store
    Given karate.log(payloads_array[0])
    And karate.log(payloads_array[1])

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[1])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[0].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate 'INSERT_LINKED_OFFER' is not applied if no valid previous linkedOffer
    * def upc = '2024110500001'
    * def division = payloads_array[2].division
    * def store = payloads_array[2].store
    Given karate.log(payloads_array[2])
    And karate.log(payloads_array[3])

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[2])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[3])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[2].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event "INSERT_CENTSOFF_BY_LINKED_OFFER" is not applied if invalid store in the request
    * def upc = '2024110500002'
    * def division = payloads_array[4].division
    * def store = payloads_array[4].store
    * def regular_price = payloads_array[4].regularPrice
    * def effective_date = parser.parseDate(payloads_array[4].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[5].emergencyPriceChanges[0].linkedOffer
    * def epc_promo_effective = parser.parseDate(payloads_array[5].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")

    Given karate.log(payloads_array[4])
    And karate.log(payloads_array[5])
    And karate.log(payloads_array[6])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd}).linked_offer_details_lkp_row

    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def lo_cents_off_amt = linked_offer_details_lkp_row.cents_off_amt

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[5])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_epc_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[6])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[4].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    And match store_prices_row.cents_off_amt == lo_cents_off_amt
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0.0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == +(regular_price - lo_cents_off_amt).toFixed(1)
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[4].regularNFor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[5].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event "INSERT_REGULAR" is not applied if negative regular price
    * def upc = '2024110500003'
    * def epc_nfor = 2
    * def division = payloads_array[7].division
    * def store = payloads_array[7].store
    * def effective_date = parser.parseDate(payloads_array[7].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    Given karate.log(payloads_array[7])
    And karate.log(payloads_array[8])

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[7])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_REGULAR in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[8])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[7].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event "INSERT_PROMO" is not applied if negative promoNFor
    * def upc = '2024110500004'
    * def division = payloads_array[9].division
    * def store = payloads_array[9].store
    * def effective_date = parser.parseDate(payloads_array[9].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def epc_promo_effective = parser.parseDate(payloads_array[10].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def epc_promo_expiration = payloads_array[10].emergencyPriceChanges[0].promoExpirationDate

    Given karate.log(payloads_array[9])
    And karate.log(payloads_array[10])

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[9])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_PROMO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[10])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[7].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event "INSERT_REGULAR_BY_LINKED_OFFER" isn't applied if negative regularNFor
    * def upc = '2024110500005'
    * def division = payloads_array[11].division
    * def store = payloads_array[11].store
    * def effective_date = parser.parseDate(payloads_array[11].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[12].emergencyPriceChanges[0].linkedOffer

    Given karate.log(payloads_array[11])
    And karate.log(payloads_array[12])
    And karate.log(payloads_array[13])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd}).linked_offer_details_lkp_row

    * def lo_reduced_price = linked_offer_details_lkp_row.reduced_price_amt
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def epc_promo_effective = parser.parseDate(payloads_array[5].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[11])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[12])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_epc_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[13])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[7].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "N"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == lo_reduced_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[11].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[11].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[12].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event "INSERT_REGULAR_WITH_PROMO_DELETE" isn't applied if negative regularNFor in the request

    * def upc = '2024110500006'
    * def division = payloads_array[14].division
    * def store = payloads_array[14].store
    * def effective_date = parser.parseDate(payloads_array[14].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[15].emergencyPriceChanges[0].linkedOffer

    Given karate.log(payloads_array[14])
    And karate.log(payloads_array[15])
    And karate.log(payloads_array[16])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd}).linked_offer_details_lkp_row

    * def lo_reduced_price = linked_offer_details_lkp_row.reduced_price_amt
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def epc_promo_effective = parser.parseDate(payloads_array[15].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[14])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[15])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_epc_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[16])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[7].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == lo_reduced_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[14].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[14].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[15].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event "DELETE_PROMO" isn't applied if null store

    * def upc = '2024110500007'
    * def division = payloads_array[17].division
    * def store = payloads_array[17].store
    * def effective_date = parser.parseDate(payloads_array[17].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[18].emergencyPriceChanges[0].linkedOffer

    Given karate.log(payloads_array[17])
    And karate.log(payloads_array[18])
    And karate.log(payloads_array[19])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd}).linked_offer_details_lkp_row

    * def lo_reduced_price = linked_offer_details_lkp_row.reduced_price_amt
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def epc_promo_effective = parser.parseDate(payloads_array[18].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[17])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[18])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_epc_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[19])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[7].effDate, "yyyy-MM-dd") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == lo_reduced_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[17].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[17].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[18].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

