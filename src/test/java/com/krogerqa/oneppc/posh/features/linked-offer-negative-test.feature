Feature: Linked Offer (Azure) Negative test cases
  Background:
    * configure ssl = true
    * def sql_utility = Java.type('com.krogerqa.oneppc.utils.SqlUtility')
    * def sql_server_session = sql_utility.getSqlConnection( microsoft_sql_db_url, microsoft_sql_db_user,  microsoft_sql_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    #Read and mock the test payload
    * table events
      | event                               | cpurKma         | cpurDiv       | cpurCoupon      | cpurEffDate   | cpurExpDate   | cpurRedPrice1 | cpurRedQty    | cpurCentsOff    | cpurPcntItems     | cpurBuyxGet1  | cpurCouponType |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '0145'          | '0145'        | '2025022500000' |'#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '01'            | '01'          | '2025022500001' |'#notpresent'  | '#notpresent' | '0'           | '#notpresent' | '#notpresent'   | '#notpresent'     | 1             | 'B'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '01a'           | '01a'         | '2025022500002' |'#notpresent'  | '#notpresent' | '0'           | '#notpresent' | '0.50'          | '#notpresent'     | '#notpresent' | 'C'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '20250'         |'#notpresent'  | '#notpresent' | '0'           | '#notpresent' | '#notpresent'   | '15'              | '#notpresent' | 'P'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '20250225000044'|"2024-10-25"   | '#notpresent' | '0'           | '#notpresent' | '#notpresent'   | '#notpresent'     | 1             | 'B'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '014'           | '014'         | '2025022500005' |'#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | ''             |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022500006' |"2026-01-25"   | "2026-02-25"  | '0'           | '-1'          | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022500007' |"2024-10-25"   | '#notpresent' | '0'           | '#notpresent' | '#notpresent'   | '#notpresent'     | -1            | 'B'            |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads

  #----------------------------------------------------Scenario 1----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with division > 3 digits (Negative)

    * def linked_offer_cd = '2025022500000'
    * def division_id = payloads_array[0].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[0])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[0].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[0].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == payloads_array[0].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[0].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[0].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[0].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[0].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 04:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == 'null'

  #----------------------------------------------------Scenario 2----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with division < 3 digits (Negative)

    * def linked_offer_cd = '2025022500001'
    * def division_id = payloads_array[1].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[1])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[1].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[1].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == payloads_array[1].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[1].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[1].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[1].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[1].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 04:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == +payloads_array[1].cpurBuyxGet1

  #----------------------------------------------------Scenario 3----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with division with non numeric symbols (Negative)

    * def linked_offer_cd = '2025022500002'
    * def division_id = payloads_array[2].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[2])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[2].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[2].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == payloads_array[2].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[2].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[2].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[2].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[2].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 04:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == 'null'

  #----------------------------------------------------Scenario 4----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with PROMO CD < 13 (Negative)

    * def linked_offer_cd = '20250'
    * def division_id = payloads_array[3].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[3])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[3].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[3].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == payloads_array[3].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[3].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[3].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[3].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[3].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 04:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == 'null'


  #----------------------------------------------------Scenario 5----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with PROMO CD > 13 (Negative)

    * def linked_offer_cd = '20250225000044'
    * def division_id = payloads_array[4].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[4])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[4].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[4].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == payloads_array[4].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[4].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[4].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[4].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[4].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 04:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == 1

  #----------------------------------------------------Scenario 6----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with invalid cpurCouponType

    * def linked_offer_cd = '2025022500005'
    * def division_id = payloads_array[5].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[5])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[5].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[5].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == payloads_array[5].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[5].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[5].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[5].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[5].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 04:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == "null"

  #----------------------------------------------------Scenario 7----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: NetValue LOD with invalid cpurRedQty

    * def linked_offer_cd = '2025022500006'
    * def division_id = payloads_array[6].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[6])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[6].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[6].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == +payloads_array[6].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[6].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[6].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[6].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[6].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == "null"

  #----------------------------------------------------Scenario 8----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: BOGO LOD with invalid cpurRedQty

    * def linked_offer_cd = '2025022500007'
    * def division_id = payloads_array[7].cpurKma

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * def pos_bad_data_rs = sql_utility.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[7])

    #Validate record was successfully inserted into one_ppc_linked_offer_bad_data table
    * def linked_offer_bad_data_list = sql_utility.query(sql_server_session, "select * from oneppc.one_ppc_linked_offer_bad_data where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division_id + "';")
    * def linked_offer_bad_data_row = get[0] linked_offer_bad_data_list[0:]

    Then match linked_offer_bad_data_row.division_id == division_id
    And match linked_offer_bad_data_row.linked_offer_cd == linked_offer_cd
    * def actual_created_ts = parser.parseDate(linked_offer_bad_data_row.created_ts, "yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_bad_data_row.error_cd == '2004'
    And match linked_offer_bad_data_row.error_message_txt == "LOD-PROCESSING FAILURE"
    And match linked_offer_bad_data_row.event_type_txt == "LINKED_OFFER_UPSERT_DETAILS"
    And match linked_offer_bad_data_row.pct_off_vlu == +payloads_array[7].cpurPcntItems
    And match linked_offer_bad_data_row.reduced_price_amt == +payloads_array[7].cpurRedPrice1
    And match linked_offer_bad_data_row.reduced_qty_cnt == +payloads_array[7].cpurRedQty
    And match linked_offer_bad_data_row.coupon_type_cd == payloads_array[7].cpurCouponType
    And match linked_offer_bad_data_row.cents_off_amt == +payloads_array[7].cpurCentsOff
    * def actual_expiration_ts = parser.parseDate(payloads_array[7].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd 05:00:00.0")
    And match linked_offer_bad_data_row.expiration_ts == actual_expiration_ts
    * def actual_effective_ts = parser.parseDate(payloads_array[7].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd 04:00:00.0")
    And match linked_offer_bad_data_row.effective_ts == actual_effective_ts
    And match linked_offer_bad_data_row.buy_qty == +payloads_array[7].cpurBuyxGet1
