Feature: posh consumer
  Background:
    * configure ssl = true
    * def SqlServer_Java = Java.type('com.krogerqa.karatecentral.db.Sql')
    #* def Convert_ResultSet = Java.type('com.krogerqa.karatecentral.db.SqlResultSetConverter')
    * def Convert_ResultSet = Java.type('com.krogerqa.oneppc.utils.SqlResultSetConverter')
    * def sql_server_session = SqlServer_Java.getSqlConnection( microsoft_sql_db_url, microsoft_sql_db_user,  microsoft_sql_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @regression
  Scenario: upsert_price_info event with invalid item_id into pos bad data
    * def upsert_price_info_payload =
      """
      {
        eventHeader: {
          id: '94394b8d-d0a2-4348-9e79-45e68e8604a9',
          time: 1712672870595,
          type: 'UPSERT_PRICE_INFO',
          source: 'Store Price Delivery'
        },
        upc: '998877459300',
        division: '014',
        store: '00406',
        effDate: '01/10/2024',
        orderBy: 'Unit',
        sellBy: 'Unit',
        loyaltyFlag: null,
        labelCode: 'R014',
        regularPrice: '39.99',
        regularNFor: '01',
        promoPrice: null,
        promoNFor: null,
        promoEffectiveDate: null,
        expDate: null,
        maxCpnQty: null,
        cpnNo: null,
        untFtrAm: 1,
        untPrcSizeCd: 'D',
        untOvdCd: 'D',
        easCd: 'S',
        wicFl: 'N',
        depPluNo: '0000',
        detLoyWgtCd: null,
        prcReqFl: 'N',
        itmReqFl: 'N',
        newTareCd: '0',
        rstSlsCd: '00',
        fsaFl: 'N',
        referencePriceAmt: '0.0',
        upcType: 'BASE'
      }
      """
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def id = upsert_price_info_payload.eventHeader.id
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data in one_ppc_pos_bad_data
    * def pos_bad_data_rs = SqlServer_Java.updateRowsInDbTbl(sql_server_session, "delete from oneppc.one_ppc_pos_bad_data where division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(1)
    * def pos_bad_data_rs = SqlServer_Java.getRowsFromDbTbl(sql_server_session, "select * from oneppc.one_ppc_pos_bad_data where division_id = '" + division + "' and store_id = '" + store + "' and item_id = '" + upc + "' order by created_ts desc;")
    * def pos_bad_data_list = Convert_ResultSet.convertSqlResultSetToJson(pos_bad_data_rs)
    * print pos_bad_data_list
    * def pos_bad_data_row = get[0] pos_bad_data_list[0:]

    Then match pos_bad_data_row.average_weight_per_unit_vlu == "null"
    * def actual_created_ts = parser.parseDate(pos_bad_data_row.created_ts, "yyyy-MM-dd'T'HH:mm:ss.nnnnnnnn'Z'", "yyyy-MM-dd")
    And match actual_created_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.deleted_flg == "null"
    And match pos_bad_data_row.division_id == division
    * def actual_effective_date_ts = parser.parseDate(pos_bad_data_row.effective_date_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date_ts == effective_date
    And match pos_bad_data_row.electronic_article_surveillance_cd == "S"
    And match pos_bad_data_row.error_cd == "2001"
    And match pos_bad_data_row.error_message_txt == "C1001 : INVALID ITEM ID"
    And match pos_bad_data_row.event_environment_txt == "null"
    And match pos_bad_data_row.event_guid == id
    And match pos_bad_data_row.event_payload_txt == "null"
    And match pos_bad_data_row.event_source_txt == "POS"
    * def actual_event_ts = parser.parseDate(pos_bad_data_row.event_ts, "yyyy-MM-dd'T'HH:mm:ss.nnn'Z'", "yyyy-MM-dd")
    And match actual_event_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pos_bad_data_row.event_type_txt == "UPSERT_PRICE_INFO"
    And match pos_bad_data_row.event_user_id == "null"
    And match pos_bad_data_row.exception_log_txt == "null"
    And match pos_bad_data_row.fee_links_cd == "0000"
    And match pos_bad_data_row.fsa_flg == "N"
    And match pos_bad_data_row.item_id == upc
    And match pos_bad_data_row.label_cd == "R014"
    And match pos_bad_data_row.linked_offer_cd == "null"
    And match pos_bad_data_row.loyalty_flg == "null"
    And match pos_bad_data_row.minimum_advertised_price_amt == "null"
    And match pos_bad_data_row.order_by_dsc == "Unit"
    And match pos_bad_data_row.price_required_flg == "N"
    And match pos_bad_data_row.processing_flg == "N"
    And match pos_bad_data_row.promo_expiration_date == "null"
    And match pos_bad_data_row.promo_nfor_cnt == "null"
    And match pos_bad_data_row.promo_price_amt == "null"
    And match pos_bad_data_row.promo_qty_limit_vlu == "null"
    And match pos_bad_data_row.qty_required_flg == "N"
    And match pos_bad_data_row.recall_flg == "null"
    And match pos_bad_data_row.ref_nfor_cnt == "null"
    And match pos_bad_data_row.ref_price_amt == "null"
    And match pos_bad_data_row.regular_nfor_cnt == 1
    And match pos_bad_data_row.regular_price_amt == 39.99
    And match pos_bad_data_row.restricted_sale_item_cd == "00"
    And match pos_bad_data_row.sell_by_dsc == "Unit"
    And match pos_bad_data_row.severity_sts == "null"
    And match pos_bad_data_row.store_id == store
    And match pos_bad_data_row.tare_weight_cd == "0"
    And match pos_bad_data_row.unit_fctor_amt == 1.00
    And match pos_bad_data_row.unit_of_msr_txt == "null"
    And match pos_bad_data_row.unit_per_cd == "D"
    And match pos_bad_data_row.unit_size_cd == "D"
    And match pos_bad_data_row.weight_promo_price_required_flg == "null"
    And match pos_bad_data_row.weight_regular_price_required_flg == "null"
    And match pos_bad_data_row.women_infant_child_flg == "N"
