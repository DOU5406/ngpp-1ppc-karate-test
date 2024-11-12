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

    * table list_of_items
      |upc            |division|store  |regularPrice|regularNFor|promoPrice    |promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|referenceNFor|loyaltyFlag|labelCode|effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
      |'6997410844806'|'014'   |'00383'|'7.99'      |'01'       |'4'           |'1'      |90       |'0010000010375'|'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
      |'6997410844806'|'014'   |'00383'|'7.99'      |'01'       |null          |null     |90       |null           |'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
      |'6997410844806'|'014'   |'00383'|'7.99'      |'01'       |null          |null     |90       |null           |'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
      |'7997410844806'|'014'   |'00383'|'7.99'      |'01'       |'4'           |'1'      |90       |'0010000010375'|'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
      |'7997410844806'|'014'   |'00383'|'7.99'      |'01'       |null          |null     |90       |null           |'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
      |'7997410844806'|'014'   |'00383'|'7.99'      |'01'       |null          |null     |90       |null           |'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
      |'8997410844806'|'014'   |'00383'|'7.99'      |'01'       |'4'           |'1'      |90       |'0010000010375'|'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
      |'8997410844806'|'014'   |'00383'|'7.99'      |'01'       |null          |null     |90       |null           |'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
      |'8997410844806'|'014'   |'00383'|'7.99'      |'01'       |null          |null     |90       |null           |'6.29'           |'1'          |'P'        |''       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |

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
    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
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

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_CENTSOFF_BY_LINKED_OFFER-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#    * testUtility.sleep(15)
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997420844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000015280'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997420844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000015280'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997420844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000015280'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997420844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997420844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997420844806'|'Unit'  |'Unit'   |'1'                 |
#
#    * table emergencyPriceChange
#      |division|store  |linkedOffer|centsOffAmount |timestamp                         |eventType                        |
#      |'014'   |'00383'|'15280'    |0.7            |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_CENTSOFF_BY_LINKED_OFFER'|
#
#    * print emergencyPriceChange
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}): null))
#    * print epc
#    * testUtility.sleep(15)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * print generatedPayloads
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}): null))
#
#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR_BY_LINKED_OFFER-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#    * testUtility.sleep(15)
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997430844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997430844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997430844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997430844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997430844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997430844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997430844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997430844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997430844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997430844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997430844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997430844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |division|store  |regularPrice   |regularNFor  |linkedOffer |timestamp                         |eventType                        |
#      |'014'   |'00383'|10.99          |1            |'10375'     |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_BY_LINKED_OFFER' |
#
#    * print emergencyPriceChange
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
#    * testUtility.sleep(15)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * print generatedPayloads
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression

#  Scenario: 3R3Item-Upsert Price Info-INSERT_LINKED_OFFER-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#    * testUtility.sleep(15)
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997440844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997440844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997440844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997440844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997440844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997440844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997440844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997440844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997440844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997440844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997440844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997440844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |linkedOffer  |store    |division  |eventType                 |timestamp                         |
#      |'6997440844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
#      |'7997440844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
#      |'8997440844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
  #    * testUtility.sleep(10)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * print generatedPayloads
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_PROMO-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997450844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997450844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997450844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997450844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997450844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997450844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997450844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997450844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997450844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997450844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997450844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997450844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
#      |'6997450844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
#      |'7997450844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
#      |'8997450844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR_WITH_PROMO_DELETE-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997460844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997460844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997460844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997460844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997460844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997460844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997460844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997460844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997460844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997460844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997460844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997460844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |store        |division    |timestamp                         |eventType                         |regularNFor|regularPrice|
#      |'6997460844806'   |'014'        |'00383'  |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_WITH_PROMO_DELETE'|1          |6           |
#      |'7997460844806'   |'014'        |'00383'  |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_WITH_PROMO_DELETE'|1          |6           |
#      |'8997460844806'   |'014'        |'00383'  |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR_WITH_PROMO_DELETE'|1          |6           |
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#  # Test Insert Regular over an UPSERT event is stored correctly
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997470844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997470844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997470844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997470844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997470844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997470844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997470844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997470844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997470844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997470844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997470844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997470844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
#      |'6997470844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'7997470844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'8997470844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
#    * testUtility.sleep(10)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_REGULAR-Validate Pricing Service-INSERT_REGULAR-Validate Pricing Service
#  # Test 2 - Insert Regular over an Insert Regular event
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997480844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997480844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997480844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997480844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997480844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997480844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997480844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997480844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997480844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997480844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997480844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997480844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
#      |'6997480844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'7997480844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'8997480844806'   |'014'        |'00383'  |1          |6           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
  #    * testUtility.sleep(10)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * table emergencyPriceChange
#      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
#      |'6997410844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'7997410844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'8997410844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#    * print emergencyPriceChange
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * print epc
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))


#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_PROMO-Validate Pricing Service-INSERT_REGULAR-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#  # Test 3 - Insert Regular over an Insert Promo event
#
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997490844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997490844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997490844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997490844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997490844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997490844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997490844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997490844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997490844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997490844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997490844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997490844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |division     |store    |promoPrice   |promoNFor          |promoExpirationDate                                                                |linkedOffer  |timestamp                         |eventType     |
#      |'6997490844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
#      |'7997490844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
#      |'8997490844806'   |'014'        |'00383'  |3            |1                  |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",30)|'10375'      |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_PROMO'|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
#    * testUtility.sleep(10)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#
#    * table emergencyPriceChange
#      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
#      |'6997490844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'7997490844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'8997490844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#    * print emergencyPriceChange
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * print epc
#    * testUtility.sleep(10)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-INSERT_LINKED_OFFER-Validate Pricing Service-INSERT_REGULAR-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#  # Test 4 - Insert Regular over an Insert Linked Offer event
#
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997420844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997420844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997420844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997420844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997420844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997420844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997420844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |linkedOffer  |store    |division  |eventType                 |timestamp                         |
#      |'6997420844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
#      |'7997420844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
#      |'8997420844806'   |'10375'      |'00383'  |'014'     |'INSERT_LINKED_OFFER'     |parser.getDate("MM/dd/yyyy","UTC")|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
#    * testUtility.sleep(10)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#
#    * table emergencyPriceChange
#      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
#      |'6997420844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'7997420844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'8997420844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#    * print emergencyPriceChange
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * print epc
#    * testUtility.sleep(10)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-DELETE_PROMO-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#  # Test Insert Regular over an UPSERT event is stored correctly
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997413844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997413844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997413844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997413844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997413844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997413844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997413844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997413844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997413844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997413844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997413844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997413844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |division     |store |timestamp                         |eventType     |
#      |'6997413844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
#      |'7997413844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
#      |'8997413844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * testUtility.sleep(10)
#    * print epc
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))

#  @smoke @regression
#  Scenario: 3R3Item-Upsert Price Info-DELETE_PROMO-Validate Pricing Service
#
##  1.Generate Test Data (Array of Json Object of test data )-> test data json array
#  # Test Insert Regular over an UPSERT event is stored correctly
#    * testUtility.sleep(15)
#    * table list_of_items
#      |upc            |division|store  |regularPrice|regularNFor|promoPrice|promoNFor|maxCpnQty|cpnNo          |referencePriceAmt|loyaltyFlag|labelCode    |effDate                                                                            |promoEffectiveDate                                                                |promoExpirationDate                                                                 |
#      |'6997414844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'6997414844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'6997414844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'7997414844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'7997414844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'7997414844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#      |'8997414844806'|'014'   |'00383'|7.99        |01         |4         |1        |90       |'0010000010375'|'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0) |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",0)|parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",60) |
#      |'8997414844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",61)|null                                                                              |null                                                                                |
#      |'8997414844806'|'014'   |'00383'|7.99        |01         |null      |null     |null     |null           |'6.29'           |'L'        |'PFS1'       |parser.parseDate(parser.getDate("MM/dd/yyyy","UTC"), "MM/dd/yyyy", "MM/dd/yyyy",91)|null                                                                              |null                                                                                |
#
#    * table list_of_items_attribute
#      |upc            |order_by|sell_by  |averageweightperunit|
#      |'6997414844806'|'Unit'  |'Unit'   |'1'                 |
#      |'7997414844806'|'Unit'  |'Unit'   |'1'                 |
#      |'8997414844806'|'Unit'  |'Unit'   |'1'                 |
#    * table emergencyPriceChange
#      |itemId            |division     |store |timestamp                         |eventType     |
#      |'6997414844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
#      |'7997414844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
#      |'8997414844806'   |'00383'      |'014' |parser.getDate("MM/dd/yyyy","UTC")|'DELETE_PROMO'|
#
#    * print emergencyPriceChange
#
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * karate.map(list_of_items_attribute,app_util.insert_one_ppc_item_attributes)
#    * def generatedPayloads = karate.map(list_of_items,app_util.createNRecordsForNItems)
#    * print generatedPayloads
#    # cleaning 1ppc local price table
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/delete-prices-info.feature', {"upc": payload.upc, "division": payload.division, "store": payload.store}))
##  2.Post a An event (Upsert Price Info)
#    * karate.map(generatedPayloads,payload => karate.call('classpath:com/krogerqa/oneppc/commonfeatures/upsert-price-info.feature', payload))
##  3.Extract the Created Data In DB In The JSON Array -> database json array
#
#    * def one_ppc_store_prices = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_prices = karate.distinct(one_ppc_store_prices).flat()
#    * print final_one_ppc_store_prices
#    * final_one_ppc_store_prices.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#    * print epc
#    * testUtility.sleep(15)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
#
#    * table emergencyPriceChange
#      |itemId            |store        |division |regularNFor|regularPrice|timestamp                         |eventType       |
#      |'6997410844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'7997410844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#      |'8997410844806'   |'014'        |'00383'  |1          |5           |parser.getDate("MM/dd/yyyy","UTC")|'INSERT_REGULAR'|
#    * print emergencyPriceChange
#    * def epc = read('classpath:com/krogerqa/oneppc/data/epc.json')
#    * print epc
#    * testUtility.sleep(15)
#    * karate.call('classpath:com/krogerqa/oneppc/commonfeatures/emergency-price-change.feature', epc)
#    * testUtility.sleep(15)
#    * def one_ppc_store_pricess = karate.map(generatedPayloads,payload => app_util.query_one_ppc_store_prices(payload,app_util.calculateFacilityID(payload.store,payload.division)[0]["facility_id"]))
#    * def final_one_ppc_store_pricess = karate.distinct(one_ppc_store_pricess).flat()
#    * print final_one_ppc_store_pricess
#    * print generatedPayloads
#    * final_one_ppc_store_pricess.forEach(store_price => generatedPayloads.forEach(generatedPayload => (generatedPayload.effDate == parser.parseDate(store_price.effective_date,"yyyy-MM-dd'T'HH:mm:ss'Z'","MM/dd/yyyy") && generatedPayload.upc == store_price.item_id) ? karate.call('classpath:com/krogerqa/oneppc/expectedpayloads/validate_1ppc_store_price.feature',{"store_price":store_price,"generatedPayload":generatedPayload}):null))
