Feature: Smoke test cases for HT
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * def posh_event = "STORE_PRICE_UPDATE_EVENT"

  @smoke @regression
  Scenario: Validate ht UPSERT_PRICE_INFO for regular retail price
    * table events
      | event                  | UPC             | DIVISION | STORE   | REGULAR_PRICE | REGULAR_N_FOR | EXPIRATION_DATE                  |
      | 'HT_DELETE_PRICE_INFO' | '0003700020074' | '097'    | '00440' | '#notpresent' | '#notpresent' | '#notpresent'                    |
      | 'HT_UPSERT_PRICE_INFO' | '0003700020074' | '097'    | '00440' | 10.95         | 1             | parser.getDate("MM/dd/yyyy", 30) |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]

    * def type = upsert_price_info.type
    * def upc = upsert_price_info.jsonPayload.UPC
    * def division = upsert_price_info.jsonPayload.DIVISION
    * def store = upsert_price_info.jsonPayload.STORE
    * def effective_date = parser.getDate("yyyy-MM-dd", 0)
    * def regular_price = upsert_price_info.jsonPayload.REGULAR_PRICE
    * def regular_nfor = upsert_price_info.jsonPayload.REGULAR_N_FOR

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

    #produce HT UPSERT_PRICE_INFO
    * def response = karate.call(ht_feature_path + 'ht_producer_call.feature', upsert_price_info).responseData

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": posh_event}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == posh_event
    And match store_prices_row.fee_links_cd == "0"
    And match store_prices_row.fsa_flg == "Y"
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == ""
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == regular_price
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_nfor_cnt == regular_nfor
    And match store_prices_row.regular_price_amt == regular_price
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "#"
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.women_infant_child_flg == "Y"

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @smoke @regression1
  Scenario: Validate ht UPSERT_PRICE_INFO for promo retail price
    * table events
      | event                  | UPC             | DIVISION | STORE   | REGULAR_PRICE | REGULAR_N_FOR | EXPIRATION_DATE                  | LABEL_CODE    | UNT_FTR_AM    | LOYALTY_FLAG  | PROMO_PRICE   | PROMO_N_FOR   | CPN_NO        |
      | 'HT_DELETE_PRICE_INFO' | '0003700020075' | '097'    | '00440' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' |
      | 'HT_UPSERT_PRICE_INFO' | '0003700020075' | '097'    | '00440' | 5.99          | 1             | parser.getDate("MM/dd/yyyy", 30) | 'PFS1'        | 5.99          | 'L'           | 5.79          | 1             | '10000517512' |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]

    * def type = upsert_price_info.type
    * def upc = upsert_price_info.jsonPayload.UPC
    * def division = upsert_price_info.jsonPayload.DIVISION
    * def store = upsert_price_info.jsonPayload.STORE
    * def effective_date = parser.getDate("yyyy-MM-dd", 0)
    * def regular_price = upsert_price_info.jsonPayload.REGULAR_PRICE
    * def regular_nfor = upsert_price_info.jsonPayload.REGULAR_N_FOR
    * def cpn_no = upsert_price_info.jsonPayload.CPN_NO
    * def promo_expiration_date = parser.parseDate(upsert_price_info.jsonPayload.EXPIRATION_DATE, "yyyy-MM-dd")
    * def promo_price = upsert_price_info.jsonPayload.PROMO_PRICE
    * def promo_nfor = upsert_price_info.jsonPayload.PROMO_N_FOR

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

    #produce HT UPSERT_PRICE_INFO
    * def response = karate.call(ht_feature_path + 'ht_producer_call.feature', upsert_price_info).responseData

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": posh_event}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == posh_event
    And match store_prices_row.fee_links_cd == "0"
    And match store_prices_row.fsa_flg == "Y"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == cpn_no
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd")
    And match actual_promo_effective_ts == effective_date
    And match store_prices_row.promo_equalized_price_amt == 96.66
    And match store_prices_row.promo_equalized_price_denomination == "CENT"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd")
    And match actual_promo_expiration_ts == promo_expiration_date
    And match store_prices_row.promo_nfor_cnt == promo_nfor
    And match store_prices_row.promo_price_amt == promo_price
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 1.00
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_nfor_cnt == regular_nfor
    And match store_prices_row.regular_price_amt == regular_price
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "#"
    And match store_prices_row.unit_factor_amt == regular_price
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.women_infant_child_flg == "Y"

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })
