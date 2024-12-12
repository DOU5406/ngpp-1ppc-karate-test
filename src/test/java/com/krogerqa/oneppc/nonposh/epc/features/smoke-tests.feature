Feature: non posh consumer
  Background:
    * configure ssl = true
    * def Cassandra_Java = Java.type('com.krogerqa.karatecentral.db.Cassandra')
    * def Convert_ResultSet = Java.type('com.krogerqa.karatecentral.db.CassandraResultSetConverter')
    * def cassandra_session = Cassandra_Java.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * def setepctimestamp = "2024-07-30T16:24:07.007Z"
    * def app_util = karate.call('classpath:com/krogerqa/oneppc/commonfeatures/apputils.feature')

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_PERCENTOFF_BY_LINKED_OFFER-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array

    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997410844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997410844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997410844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997410844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997410844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997410844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997410844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997410844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997410844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'P'        | ''       | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|


    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997410844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997410844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997410844806'|'Unit'  |'Unit'   |'1'                 |
    * table emergencyPriceChange
      |division|store  |linkedOffer|percentOffItems|timestamp                                                  |eventType                          |
      |'014'   |'00383'|'10375'    |0.7            |parser.getDate("yyyy-MM-dd","UTC").concat("T00:00:00.000Z")|'INSERT_PERCENTOFF_BY_LINKED_OFFER'|

    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array
    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * print app_util.one_ppc_local_price_coupons_epc_lkp("14312",generatedPayloads[0].upc)[0]
    * print app_util.query_one_ppc_local_price_linked_offer_details_lkp("014",final_one_ppc_store_prices[0].linked_offer_cd)[0]
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * print generatedPayloads
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}): null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_CENTSOFF_BY_LINKED_OFFER-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997420844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000015280'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997420844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997420844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997420844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000015280'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997420844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997420844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997420844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000015280'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997420844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997420844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|


    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997420844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997420844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997420844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |division|store  |linkedOffer|centsOffAmount |timestamp                         |eventType                        |
      |'014'   |'00383'|'15280'    |0.7            |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_CENTSOFF_BY_LINKED_OFFER'|

    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')

    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}): null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * print generatedPayloads
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}): null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR_BY_LINKED_OFFER-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997430844806' | '014'    | '00383' | '6.29'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997430844806' | '014'    | '00383' | '6.29'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997430844806' | '014'    | '00383' | '6.29'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997430844806' | '014'    | '00383' | '6.29'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997430844806' | '014'    | '00383' | '6.29'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997430844806' | '014'    | '00383' | '6.29'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997430844806' | '014'    | '00383' | '6.29'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997430844806' | '014'    | '00383' | '6.29'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997430844806' | '014'    | '00383' | '6.29'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|


    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997430844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997430844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997430844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |division|store  |regularPrice   |regularNFor  |linkedOffer |timestamp                         |eventType                        |
      |'014'   |'00383'|10.99          |1            |'10375'     |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_BY_LINKED_OFFER' |

    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')

    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * print generatedPayloads
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression

  Scenario: 3R3Item-Upsert Price Info-INSERT_LINKED_OFFER-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997440844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997440844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997440844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997440844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997440844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997440844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997440844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997440844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997440844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997440844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997440844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997440844806'|'Unit'  |'Unit'   |'1'                 |
    * table emergencyPriceChange
      |itemId            |linkedOffer  |store    |division  |eventType                 |timestamp                         |
      |'6997440844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
      |'7997440844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
      |'8997440844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * print generatedPayloads
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_PROMO-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997450844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997450844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997450844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997450844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997450844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997450844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997450844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997450844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997450844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997450844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997450844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997450844806'|'Unit'  |'Unit'   |'1'                 |
    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997450844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997450844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997450844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR_WITH_PROMO_DELETE-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array

    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997460844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997460844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997460844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997460844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997460844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997460844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997460844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997460844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997460844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997460844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997460844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997460844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |store        |division    |timestamp                         |eventType                         |regularNFor|regularPrice|
      |'6997460844806'   |'014'        |'00383'  |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_WITH_PROMO_DELETE'|1          |6           |
      |'7997460844806'   |'014'        |'00383'  |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_WITH_PROMO_DELETE'|1          |6           |
      |'8997460844806'   |'014'        |'00383'  |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_WITH_PROMO_DELETE'|1          |6           |

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
  # Test Insert Regular over an UPSERT event is stored correctly
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997470844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997470844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997470844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997470844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997470844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997470844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997470844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997470844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997470844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997470844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997470844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997470844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997470844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997470844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997470844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR-Validate Pricing Service-INSERT_REGULAR-Validate Pricing Service
  # Test 2 - Insert Regular over an Insert Regular event
#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997480844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997480844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997480844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997480844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997480844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997480844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997480844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997480844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997480844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997480844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997480844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997480844806'|'Unit'  |'Unit'   |'1'                 |
    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997480844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997480844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997480844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997480844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997480844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997480844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))


  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_PROMO-Validate Pricing Service-INSERT_REGULAR-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
  # Test 3 - Insert Regular over an Insert Promo event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997490844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997490844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997490844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997490844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997490844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997490844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997490844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997490844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997490844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997490844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997490844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997490844806'|'Unit'  |'Unit'   |'1'                 |
    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997490844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997490844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997490844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997490844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997490844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997490844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_LINKED_OFFER-Validate Pricing Service-INSERT_REGULAR-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
  # Test 4 - Insert Regular over an Insert Linked Offer event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997491844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997491844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997491844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997491844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997491844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997491844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997491844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997491844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997491844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997491844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997421844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997421844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |linkedOffer  |store    |division  |eventType                 |timestamp                         |
      |'6997421844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
      |'7997421844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
      |'8997421844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997421844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997421844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997421844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-DELETE_PROMO-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
  # Test Insert Regular over an UPSERT event is stored correctly
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997492844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997492844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997492844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997492844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997492844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997492844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997492844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997492844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997492844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997492844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997492844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997492844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |division     |store |timestamp                         |eventType     |
      |'6997492844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'7997492844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'8997492844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-DELETE_PROMO-Validate Pricing Service

#  1.Generate Test Data (Array of Json Object of test data )-> test data json array
  # Test Insert Regular over an DELETE_PROMO event is stored correctly
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997493844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997493844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997493844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997493844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997493844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997493844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997493844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997493844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997493844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997493844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997493844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997493844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |division     |store |timestamp                         |eventType     |
      |'6997493844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'7997493844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'8997493844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)

    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
#  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
#  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997493844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997493844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997493844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * testUtility.sleep(15)
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * testUtility.sleep(15)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))


  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-DELETE_PROMO-INSERT_PROMO-Validate Pricing Service

    #  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    # Test 10 - Insert Promo over an EPC Delete event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997494844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997494844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997494844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997494844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997494844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997494844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997494844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997494844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997494844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997494844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997494844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997494844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |division     |store |timestamp                         |eventType     |
      |'6997494844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'7997494844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'8997494844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)

    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
    #  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
    #  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997494844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997494844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997494844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * testUtility.sleep(15)
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * testUtility.sleep(15)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_LINKED_OFFER-INSERT_PROMO-Validate Pricing Service

    #  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    # Test 9 - Insert Promo over an Insert Linked Offer event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997495844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997495844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997495844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997495844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997495844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997495844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997495844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997495844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997495844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997495844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997495844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997495844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |linkedOffer  |store    |division  |eventType                 |timestamp                         |
      |'6997495844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
      |'7997495844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
      |'8997495844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)

    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
    #  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
    #  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997495844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997495844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997495844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * testUtility.sleep(15)
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * testUtility.sleep(15)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_PROMO-INSERT_PROMO-Validate Pricing Service

    #  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    # Test 8 - Insert Promo over an Insert Promo event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997496844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997496844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997496844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997496844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997496844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997496844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997496844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997496844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997496844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997496844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997496844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997496844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997496844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997496844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997496844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)

    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
    #  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
    #  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997496844806'   |'014'        |'00383'  |30           |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997496844806'   |'014'        |'00383'  |30           |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997496844806'   |'014'        |'00383'  |30           |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|

    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * testUtility.sleep(15)
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * testUtility.sleep(15)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR-INSERT_PROMO-Validate Pricing Service

    #  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    # Test 7 - Insert Promo over an Insert Regular event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997497844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997497844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997497844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997497844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997497844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997497844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997497844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997497844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997497844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997497844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997497844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997497844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997497844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997497844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997497844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)

    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
    #  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
    #  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997497844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997497844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997497844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|

    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * testUtility.sleep(15)
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * testUtility.sleep(15)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR-INSERT_PROMO-Validate Pricing Service

    #  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    # Test 6 - Insert Promo over an UPSERT event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997498844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997498844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997498844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997498844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997498844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997498844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997498844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997498844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997498844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997498844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997498844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997498844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
      |'6997498844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'7997498844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
      |'8997498844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)

    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
    #  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
    #  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))


  @smoke @regression
  Scenario: 3R3Item-Upsert Price Info-DELETE_PROMO-INSERT_PROMO-Validate Pricing Service

    #  1.Generate Test Data (Array of Json Object of test data )-> test data json array
    # Test 10 - Insert Regular over an EPC Delete event
    * table events
      | event               | upc             | division | store   | regularPrice | regularNFor|promoPrice|promoNFor|maxCpnQty| cpnNo          |referencePriceAmt| loyaltyFlag| labelCode| untFtrAm| untPrcSizeCd| untOvdCd | referenceNFor | easCd| promoEffectiveDate                                                                | promoExpirationDate                                                                | effDate                                                                            | itemId        | linkedOffer  | percentOffItems | centsOffAmount | timestamp    |
      | 'UPSERT_PRICE_INFO' | '6997499844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997499844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '6997499844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997499844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997499844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '7997499844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997499844806' | '014'    | '00383' | '7.99'       | '01'       | '4'      | '1'     | 90      | '0010000010375'| '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60)| parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) | '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997499844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|
      | 'UPSERT_PRICE_INFO' | '8997499844806' | '014'    | '00383' | '7.99'       | '01'       | null     | null    | null    | null           | '6.29'          | 'L'        | 'PFS1'   | 1       | 'A'         | 'A'      | '1'           | null | null                                                                              | null                                                                               | parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)| '#notpresent' | '#notpresent'| '#notpresent'   | '#notpresent'  | '#notpresent'|

    * table list_of_items_attribute
      |upc            |order_by|sell_by  |averageweightperunit|
      |'6997499844806'|'Unit'  |'Unit'   |'1'                 |
      |'7997499844806'|'Unit'  |'Unit'   |'1'                 |
      |'8997499844806'|'Unit'  |'Unit'   |'1'                 |

    * table emergencyPriceChange
      |itemId            |division     |store |timestamp                         |eventType     |
      |'6997499844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'7997499844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
      |'8997499844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|

    * print emergencyPriceChange

    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)

    * def generatedPayloads = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature', { data: { events: events } }).final_payloads
    * print generatedPayloads
    # cleaning 1ppc local price table
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
    #  2.Post a An event (Upsert Price Info)
    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
    #  3.Extract the Created Data In DB In The JSON Array -> database json array

    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
    * print final_one_ppc_store_prices
    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
    * print epc
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

    * table emergencyPriceChange
      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
      |'6997499844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'7997499844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
      |'8997499844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
    * print emergencyPriceChange
    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
    * print epc
    * testUtility.sleep(15)
    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
    * testUtility.sleep(15)
    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
    * print final_one_ppc_store_pricess
    * print generatedPayloads
    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
