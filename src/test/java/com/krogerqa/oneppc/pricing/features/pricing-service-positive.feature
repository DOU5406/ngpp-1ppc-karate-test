Feature: Pricing Service (Azure) Automated smoke test suite
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * configure retry = { count: 3, interval: 500 }

    #Read and mock the test payload
    * table events
      | id | event                               | upc             | division      | store         | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode    | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate  | twoTierEligibleFlag | itemIds                            | linkedOffer   | effDate       | transactionDate | giveAllPrices | handoffZipCode | level          |
      | 0  | 'UPSERT_PRICE_INFO'                 | '0019235703709' | '#notpresent' | '#notpresent' | 22.95         | '#notpresent' | '#notpresent' | null          | '0010000010375' | '10.0'            | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 1  | 'UPSERT_PRICE_INFO'                 | '0019235703710' | '#notpresent' | '#notpresent' | 9.99          | 15.50         | 2             | 99            | '987654322'     | '0.0'             | null          | 'R018'       | 1             | "Y"           | "Y"           | 1             | null          | "10/22/2024"       | "01/22/2025"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 2  | 'UPSERT_PRICE_INFO'                 | '0019235703711' | '#notpresent' | '#notpresent' | 7.50          | 6.50          | 1             | 99            | '987654323'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | null          | "05/22/2025"       | "05/30/2025"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | '05/10/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 3  | 'UPSERT_PRICE_INFO'                 | '0019235703711' | '#notpresent' | '#notpresent' | 8.50          | 16            | 2             | 15            | '202410221'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | null          | "07/23/2026"       | "07/22/2026"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | "06/17/2026"  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 4  | 'UPSERT_PRICE_INFO'                 | '0019235703712' | '#notpresent' | '#notpresent' | 4.5           | 8             | 2             | 99            | '987654324'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | "10/22/2024"       | "01/22/2025"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 5  | 'UPSERT_PRICE_INFO'                 | '0019235703712' | '#notpresent' | '#notpresent' | 6             | 5             | 1             | 50            | '202410222'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | "01/23/2025"       | "02/22/2025"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | "01/10/2026"  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 6  | 'UPSERT_PRICE_INFO'                 | '0019235703715' | '#notpresent' | '#notpresent' | 99.99         | '#notpresent' | '#notpresent' | null          | '0010000010375' | '5.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | "12/01/2025"  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 7  | 'UPSERT_PRICE_INFO'                 | '0019235703716' | '#notpresent' | '#notpresent' | 3.99          | 7             | 1             | 25            | '987654479'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | "01/22/2025"       | "02/22/2025"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | "01/01/2025"  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 8  | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0019235703709']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 9  | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0019235703710']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 10 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0019235703711']                  | '#notpresent' | '#notpresent' | '#notpresent'   | true          | '#notpresent'  | '#notpresent'  |
      | 11 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0019235703712']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 12 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0019235703715']                  | '#notpresent' | '#notpresent' | "2025-12-02"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 13 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0019235703716']                  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 14 | 'UPSERT_PRICE_INFO'                 | '0007934611741' | '#notpresent' | '00383'       | 10.50         | '#notpresent' | '#notpresent' | null          | '0090000009876' | '0.0'             | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '01/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 15 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0007934611741']                  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 16 | 'UPSERT_PRICE_INFO'                 | '0007675016062' | '#notpresent' | '00383'       | 10.50         | '#notpresent' | '#notpresent' | null          | '0090000009876' | '1.0'             | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '01/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 17 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0007675008144']                  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 18 | 'REGIONAL_REGULAR'                  | '0002108103377' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 19 | 'PRICING_SERVICE'                   | '#notpresent'   | null          | null          | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0002108133428']                  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '19703'        |  null          |
      | 20 | 'UPSERT_PRICE_INFO'                 | '0007166200048' | '#notpresent' | '00383'       | '6.50'        | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '01/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 21 | 'UPSERT_PRICE_INFO'                 | '0007042401333' | '#notpresent' | '00383'       | '9.99'        | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '01/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 22 | 'PRICING_SERVICE'                   | '#notpresent'   | null          | null          | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0007166200641','0007042408103']  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '19703'        |  null          |
      | 23 | 'UPSERT_PRICE_INFO'                 | '0400604804113' | '#notpresent' | '00383'       | '3.15'        | 6             | 2             | null          | '0090000009876' | '1.0'             | null          | 'R018'       | 0             | null          | null          | 2             | '#notpresent' | "10/22/2024"       | "05/30/2026"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | '01/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 24 | 'UPSERT_PRICE_INFO'                 | '0019640920937' | '#notpresent' | '00383'       | '2.25'        | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '1.0'             | null          | 'R018'       | 0             | null          | null          | 2             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '01/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 25 | 'PRICING_SERVICE'                   | '#notpresent'   | null          | null          | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0400604804113','0000000096440']  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '#notpresent'  |  null          |
      | 26 | 'REGIONAL_REGULAR'                  | '0087999900462' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 27 | 'PRICING_SERVICE'                   | '#notpresent'   | null          | null          | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0087999900462']                  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '19703'        |  null          |
      | 28 | 'REGIONAL_REGULAR'                  | '0001111018193' | '#notpresent' | null          | '9.99'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 29 | 'REGIONAL_REGULAR'                  | '0085007400566' | '#notpresent' | null          | '5.15'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 30 | 'PRICING_SERVICE'                   | '#notpresent'   | null          | null          | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0001111018193','0068692444662']  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '19703'        |  null          |
      | 31 | 'REGIONAL_REGULAR'                  | '0005465210354' | '#notpresent' | null          | '7.50'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 32 | 'REGIONAL_REGULAR'                  | '0007654940049' | '#notpresent' | null          | '14.25'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 33 | 'PRICING_SERVICE'                   | '#notpresent'   | null          | null          | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['0068692433109','0068692455755']  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' | '19703'        |  null          |
      | 34 | 'UPSERT_PRICE_INFO'                 | '2025052000000' | '#notpresent' | '00383'       | 2.95          | '#notpresent' | '#notpresent' | null          | '0010000010375' | '0.0'             | null          | ''           | '#notpresent' | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | ''                  | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 35 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025052000000']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 36 | 'UPSERT_PRICE_INFO'                 | '2025052000001' | '#notpresent' | '00383'       | 1.15          | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | null         | '#notpresent' | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | null                | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 37 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025052000001']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 38 | 'UPSERT_PRICE_INFO'                 | '2025071500000' | '#notpresent' | '00383'       | 12.99         | '#notpresent' | '#notpresent' | null          | '0010000010375' | '10.0'            | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 39 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500000']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 40 | 'UPSERT_PRICE_INFO'                 | '2025071500001' | '#notpresent' | '00383'       | 5.50          | '#notpresent' | '#notpresent' | null          | '0010000010375' | '0.0'             | null          | 'R018'       | 0             | null          | null          | 2             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 41 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500001']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 42 | 'UPSERT_PRICE_INFO'                 | '2025071500002' | '#notpresent' | '00383'       | 29.50         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'L'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 43 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500002']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 44 | 'UPSERT_PRICE_INFO'                 | '2025071500003' | '#notpresent' | '00383'       | 11.11         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '9.0'             | null          | 'M'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 45 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500003']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 46 | 'UPSERT_PRICE_INFO'                 | '2025071500004' | '#notpresent' | '00383'       | 15            | 15            | 2             | '99'          | '0010000027153' | '1.0'             | 'B'           | 'CLB0'       | 0             | null          | null          | 1             | '#notpresent' | "10/22/2024"       | "10/22/2027"         | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 47 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500004']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 48 | 'UPSERT_PRICE_INFO'                 | '2025071500005' | '#notpresent' | '00383'       | 17            | 45            | 2             | '99'          | '0010000027154' | '1.0'             | 'L'           | 'WQTY'       | 0             | null          | null          | 1             | '#notpresent' | "10/22/2024"       | "10/22/2027"         | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 49 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500005']                  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 50 | 'UPSERT_PRICE_INFO'                 | '2025071500010' | '#notpresent' | '00383'       | 12            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '1.0'             | 'L'           | 'M'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 51 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500010']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 52 | 'UPSERT_PRICE_INFO'                 | '2025071500011' | '#notpresent' | '00383'       | 10            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '1.0'             | 'L'           | 'M'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 53 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500011']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 54 | 'UPSERT_PRICE_INFO'                 | '2025071500012' | '#notpresent' | '00383'       | 25            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '1.0'             | 'L'           | 'M'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 55 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500012']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 56 | 'UPSERT_PRICE_INFO'                 | '2025071500013' | '#notpresent' | '00383'       | 13            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '1.0'             | 'L'           | 'M'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 57 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500013']                  | '#notpresent' | '#notpresent' | "2025-11-30"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 58 | 'UPSERT_PRICE_INFO'                 | '2025071500014' | '#notpresent' | '00383'       | 6             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '1.0'             | 'L'           | 'M'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 59 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500014']                  | '#notpresent' | '#notpresent' | "2025-11-30"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 60 | 'UPSERT_PRICE_INFO'                 | '2025071500015' | '#notpresent' | '00383'       | 8             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '1.0'             | 'L'           | 'M'          | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 61 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500015']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 62 | 'UPSERT_PRICE_INFO'                 | '2025071500016' | '#notpresent' | '00383'       | 9.99          | 15.50         | 2             | 99            | '987654322'     | '0.0'             | null          | 'R018'       | 1             | "Y"           | "Y"           | 1             | null          | "01/22/2024"       | "01/22/2027"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 63 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025071500016']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 64 | 'UPSERT_PRICE_INFO'                 | '2025090200000' | '#notpresent' | '00383'       | 19.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '25.0'            | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 65 | 'UPSERT_PRICE_INFO'                 | '2025090200001' | '#notpresent' | '00383'       | 22.95         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '#notpresent'     | null          | 'L'          | 0             | null          | null          | 0             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 66 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200000','2025090200001']  | '#notpresent' | '#notpresent' | "2024-10-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 67 | 'UPSERT_PRICE_INFO'                 | '2025090200002' | '#notpresent' | '00383'       | 15.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '17.00'           | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 68 | 'UPSERT_PRICE_INFO'                 | '2025090200003' | '#notpresent' | '00383'       | 11.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '14.15'           | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 69 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200002','2025090200003']  | '#notpresent' | '#notpresent' | "2024-10-22"    | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 70 | 'UPSERT_PRICE_INFO'                 | '2025090200004' | '#notpresent' | '00383'       | 15.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '#notpresent'     | null          | 'L'          | 0             | null          | null          | 0             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '05/05/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 71 | 'UPSERT_PRICE_INFO'                 | '2025090200004' | '#notpresent' | '00383'       | 11.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '14.15'           | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '05/10/2027'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 72 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200004']                  | '#notpresent' | '#notpresent' | "2024-10-22"    | true          | '#notpresent'  | '#notpresent'  |
      | 73 | 'UPSERT_PRICE_INFO'                 | '2025090200005' | '#notpresent' | '00383'       | 11.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '14.15'           | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '05/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 74 | 'UPSERT_PRICE_INFO'                 | '2025090200005' | '#notpresent' | '00383'       | 15.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '#notpresent'     | null          | 'L'          | 0             | null          | null          | 0             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '05/05/2027'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 75 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200005']                  | '#notpresent' | '#notpresent' | "2024-10-22"    | true          | '#notpresent'  | '#notpresent'  |
      | 76 | 'UPSERT_PRICE_INFO'                 | '2025090200006' | '#notpresent' | '00383'       | 15.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '#notpresent'     | null          | 'L'          | 0             | null          | null          | 0             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'N'                 | '#notpresent'                      | '#notpresent' | '05/05/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 77 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200006']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | false         | '#notpresent'  | '#notpresent'  |
      | 78 | 'UPSERT_PRICE_INFO'                 | '2025090200007' | '#notpresent' | '00383'       | 11.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '14.15'           | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '05/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 79 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200007']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | false         | '#notpresent'  | '#notpresent'  |
      | 80 | 'UPSERT_PRICE_INFO'                 | '2025090200008' | '#notpresent' | '00383'       | 11.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '14.15'           | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '05/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 81 | 'UPSERT_PRICE_INFO'                 | '2025090200009' | '#notpresent' | '00383'       | 9.99          | 15.50         | 2             | 99            | '46829'         | '#notpresent'     | null          | 'M'          | 1             | "Y"           | "Y"           | 0             | null          | "10/22/2024"       | "01/22/2025"         | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 82 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200008', '2025090200009'] | '#notpresent' | '#notpresent' | "2024-10-22"    | true          | '#notpresent'  | '#notpresent'  |
      | 83 | 'UPSERT_PRICE_INFO'                 | '2025090200010' | '#notpresent' | '00383'       | 11.99         | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '14.15'           | null          | 'TWTR'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | 'Y'                 | '#notpresent'                      | '#notpresent' | '05/01/2025'  | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent'  |
      | 84 | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'       | ['2025090200100']                  | '#notpresent' | '#notpresent' | "2025-10-22"    | false         | '#notpresent'  | '#notpresent'  |


    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @smoke @regression
  Scenario: Validate Pricing service returns the correct information from a POSH regular price for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    * def upc = "0019235703709"
    * def new_price = 22.95
    * def reg_expected_description = '$' + new_price.toString()
    * def division = payloads_array[0].division
    * def store = payloads_array[0].store
    * def effective_date = parser.parseDate(payloads_array[0].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[8]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 5
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == payloads_array[0].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[0].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns the correct information from a POSH price with promo for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    * def upc = "0019235703710"
    * def new_price = 9.99
    * def reg_expected_description = '$' + new_price.toString()
    * def promoPrice = 15.50
    * def promoNFor = 2
    * def expected_default_description =  promoNFor.toString() + ' for $' + promoPrice.toString() + "0"
    * def promo_expected_description =  promoNFor.toString() + '/$' + promoPrice.toString() + "0"
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654322"

    * def division = payloads_array[1].division
    * def store = payloads_array[1].store
    * print payloads_array[1].store
    * def effective_date = parser.parseDate(payloads_array[1].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[1].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[1].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[1])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[9]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit == "PER PAIR"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination == "DOLLAR"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    And match pricingServiceResponse[0].store.promo.defaultDescription == expected_default_description
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == promo_expected_description
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER PAIR"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "DOLLAR"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == (promoPrice/promoNFor)
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse[0].store.labelCode == payloads_array[1].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[1].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns all active and future prices if we send "true" in the "giveAllPrices" property.

    * def upc = "0019235703711"
    * def new_price = 7.50
    * def promoPrice = 6.50
    * def promoNFor = 1
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654323"

    * def secondPrice = 8.50
    * def secondPromoPrice = 16
    * def secondPromoNFor = 2
    * def secondPromoEffective = "01/23/2025"
    * def secondPromoExpiration = "02/22/2025"
    * def secondMaxCpn = 15
    * def secondCpnNo = "202410221"
    * def secondRegEffectiveDate = "01/10/2025"

    * def division = payloads_array[2].division
    * def store = payloads_array[2].store
    * def effective_date = parser.parseDate(payloads_array[2].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[2].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[2].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[2])

    #Produce upsert_price_info in desp for the second price
    And karate.call('classpath:com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[3])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    * def second_effective_date = parser.parseDate(payloads_array[3].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_promo_effective_date = parser.parseDate(payloads_array[3].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_expiration_date = parser.parseDate(payloads_array[3].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[10]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].storePrices[0].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].storePrices[0].orderBy == orderByLowerCase
    And match pricingServiceResponse[0].storePrices[0].sellBy == sellByLowerCase
    And match pricingServiceResponse[0].storePrices[0].womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].feeLinksCd == "0000"
    And match pricingServiceResponse[0].storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[0].tareWeightCd == "0"
    And match pricingServiceResponse[0].storePrices[0].restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].priceRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[0].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[0].referenceNFor == 1
    And match pricingServiceResponse[0].storePrices[0].price.regular.unitPrice == new_price
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.count == 1
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.price == new_price
    And match pricingServiceResponse[0].storePrices[0].price.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].storePrices[0].price.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].storePrices[0].price.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].storePrices[0].price.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].storePrices[0].price.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse[0].storePrices[0].labelCode == payloads_array[2].labelCode
    And match pricingServiceResponse[0].storePrices[0].twoTierEligibleFlag == payloads_array[2].twoTierEligibleFlag

    #Validations to confirm information from the SECOND price is correct in PRICING SERVICE
    And match pricingServiceResponse[0].storePrices[1].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == second_effective_date
    And match pricingServiceResponse[0].storePrices[1].orderBy == orderByLowerCase
    And match pricingServiceResponse[0].storePrices[1].sellBy == sellByLowerCase
    And match pricingServiceResponse[0].storePrices[1].womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].feeLinksCd == "0000"
    And match pricingServiceResponse[0].storePrices[1].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[1].tareWeightCd == "0"
    And match pricingServiceResponse[0].storePrices[1].restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].storePrices[1].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].priceRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[1].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[1].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[1].referenceNFor == 1
    And match pricingServiceResponse[0].storePrices[1].price.regular.unitPrice == secondPrice
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.count == 1
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.price == secondPrice
    And match pricingServiceResponse[0].storePrices[1].price.promo.unitPrice  == (secondPromoPrice/secondPromoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == second_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == second_promo_effective_date
    And match pricingServiceResponse[0].storePrices[1].price.promo.quantityLimit  == secondMaxCpn
    And match pricingServiceResponse[0].storePrices[1].price.promo.nFor.count  == secondPromoNFor
    And match pricingServiceResponse[0].storePrices[1].price.promo.nFor.price  == secondPromoPrice
    And match pricingServiceResponse[0].storePrices[1].price.promo.linkedOfferCode  == secondCpnNo
    And match pricingServiceResponse[0].storePrices[1].labelCode == payloads_array[3].labelCode
    And match pricingServiceResponse[0].storePrices[1].twoTierEligibleFlag == payloads_array[3].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns the correct ONLY the current price if we send "false" in the "giveAllPrices" property.

    * def upc = "0019235703712"
    * def new_price = 4.5
    * def promoPrice = 8
    * def promoNFor = 2
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654324"

    * def secondPrice = 6
    * def secondPromoPrice = 5
    * def secondPromoNFor = 1
    * def secondPromoEffective = "01/23/2025"
    * def secondPromoExpiration = "02/22/2025"
    * def secondMaxCpn = 50
    * def secondCpnNo = "202410222"
    * def secondRegEffectiveDate = "01/10/2025"

    * def division = payloads_array[4].division
    * def store = payloads_array[4].store
    * def effective_date = parser.parseDate(payloads_array[4].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[4].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[4].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[5])

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[11]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse[0].store.labelCode == payloads_array[5].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[5].twoTierEligibleFlag
    And match pricingServiceResponse[1] == '#notpresent'
    And match pricingServiceResponse[0].store[1] == '#notpresent'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns a future regular price if we send a transaction date in the future.

    #Read and mock the test payload
    * def upc = "0019235703715"
    * def new_price = 99.99
    * def regular_effective_date = "12/01/2025"
    * def transaction_date = "2025-12-02"

    * def division = payloads_array[6].division
    * def store = payloads_array[6].store
    * def effective_date = parser.parseDate(payloads_array[6].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[6])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[12]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == payloads_array[6].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[6].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns a future promo price if we send a transaction date in the future.
    #Read and mock the test payload
    * def upc = "0019235703716"
    * def new_price = 3.99
    * def regular_effective_date = "01/01/2025"
    * def promoPrice = 7
    * def promoNFor = 1
    * def promoEffective = "01/22/2025"
    * def promoExpiration = "02/22/2025"
    * def transaction_date = "2025-01-22"
    * def maxCpn = 25
    * def cpnNo = "987654479"

    * def division = payloads_array[7].division
    * def store = payloads_array[7].store
    * def effective_date = parser.parseDate(payloads_array[7].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[7].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[7].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[7])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[13]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    #Validations of Pricing Service response
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse[0].store.labelCode == payloads_array[7].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[7].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate Pricing Service retrieves correct information from the Base Item by using its base_item_id in the request.
    * def upc = "0007934611741"
    * def new_price = payloads_array[14].regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def division = payloads_array[14].division
    * def store = payloads_array[14].store
    * def effective_date = parser.parseDate(payloads_array[14].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[14])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[15]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == ''
    And match pricingServiceResponse[0].store.sellBy == ''
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == payloads_array[14].easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.fsaFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 5
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == payloads_array[14].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[14].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate Pricing Service retrieves correct information from the Base Item by using its trailer_item_id in the request.
    * def upc = "0007675016062"
    * def trailer_item = "0007675008144"
    * def new_price = payloads_array[16].regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def division = payloads_array[16].division
    * def store = payloads_array[16].store
    * def effective_date = parser.parseDate(payloads_array[14].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Insert Base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailer_item, "base_item_id": upc})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[16])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[17]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == trailer_item
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == 'unit'
    And match pricingServiceResponse[0].store.sellBy == 'unit'
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == payloads_array[14].easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.fsaFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "TRAILER"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 5
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == payloads_array[16].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[16].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp and base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailer_item})

  @regression
  Scenario: Validate Pricing Service retrieves correct information of a Regional Item by using its trailer_item_id in the request.
    * def upc = "0002108103377"
    * def trailer_item = "0002108133428"
    * def clusterCode = payloads_array[18].clusterCode
    * def new_price = payloads_array[18].regularPrice
    * def effective_date = parser.parseDate(payloads_array[18].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": effective_date})

    #Insert Base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailer_item, "base_item_id": upc})

    #Produce REGIONAL_REGULAR in desp
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[18])

    #Produce pricing service call and store Pricing Service response in a variable
    * payloads_array[19].filter.level = 'regional'
    * payloads_array[19].filter.division = null
    * payloads_array[19].filter.store = null
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[19]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == trailer_item
    And match pricingServiceResponse[0].regional.clusterCode == clusterCode
    And match pricingServiceResponse[0].regional.regular.nFor.count == 1
    And match pricingServiceResponse[0].regional.regular.nFor.price == +new_price
    And match pricingServiceResponse[0].regional.regular.unitPrice == +new_price
    And match pricingServiceResponse[0].regional.promo == null
    And match pricingServiceResponse[0].regional.linkedOfferCode == ''
    And match pricingServiceResponse[0].regional.orderByDsc == ''
    And match pricingServiceResponse[0].regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].regional.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].regional.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].regional.upcType == 'TRAILER'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[18].effectiveDate})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailer_item})

  @regression
  Scenario: Validate Pricing Service retrieves correct information from the Base Item by using its trailer_item_id in the request.
    * def upc1 = "0007166200048"
    * def upc2 = "0007042401333"
    * def trailerItem1 = "0007166200641"
    * def trailerItem2 = "0007042408103"
    * def reg_expected_description1 = '$' + payloads_array[20].regularPrice.toString()
    * def reg_expected_description2 = '$' + payloads_array[21].regularPrice.toString()
    * def division = payloads_array[20].division
    * def store = payloads_array[20].store
    * def effective_date = parser.parseDate(payloads_array[20].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc2, "division": division, "store": store})

    #Insert Base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailerItem1, "base_item_id": upc1})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailerItem2, "base_item_id": upc2})

    #Produce upsert_price_info in desp for upc1
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[20])
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[21])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[22]
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    * match pricingServiceResponse[0].itemId == trailerItem2
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == 'unit'
    And match pricingServiceResponse[0].store.sellBy == 'unit'
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == payloads_array[21].easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.fsaFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "TRAILER"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == +payloads_array[21].regularPrice
    And match pricingServiceResponse[0].store.regular.defaultDescription == reg_expected_description2
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == +payloads_array[21].regularPrice
    And match pricingServiceResponse[0].store.labelCode == payloads_array[21].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[21].twoTierEligibleFlag

    Given match pricingServiceResponse[1].itemId == trailerItem1
    And match pricingServiceResponse[1].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[1].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[1].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[1].store.orderBy == 'unit'
    And match pricingServiceResponse[1].store.sellBy == 'unit'
    And match pricingServiceResponse[1].store.electronicArticleSurveillanceCd == payloads_array[20].easCd
    And match pricingServiceResponse[1].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[1].store.feeLinksCd == "0000"
    And match pricingServiceResponse[1].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[1].store.tareWeightCd == "0"
    And match pricingServiceResponse[1].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[1].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[1].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[1].store.fsaFlg == "N"
    And match pricingServiceResponse[1].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[1].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[1].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[1].store.upcType == "TRAILER"
    And match pricingServiceResponse[1].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[1].store.referenceNFor == 5
    And match pricingServiceResponse[1].store.regular.unitPrice == +payloads_array[20].regularPrice
    And match pricingServiceResponse[1].store.regular.defaultDescription == reg_expected_description1
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse[1].store.regular.nFor.count == 1
    And match pricingServiceResponse[1].store.regular.nFor.price == +payloads_array[20].regularPrice
    And match pricingServiceResponse[1].store.labelCode == payloads_array[20].labelCode
    And match pricingServiceResponse[1].store.twoTierEligibleFlag == payloads_array[20].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc2, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailerItem1})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailerItem2})

  @regression
  Scenario: Validate Pricing service returns correct information for store items with mixed prices (regular/promo) and mixed upc types (base/trailer) in the request
    * def upc1 = "0400604804113"
    * def upc2 = "0019640920937"
    * def trailerItem2 = "0000000096440"
    * def reg_expected_description1 = '$' + payloads_array[23].regularPrice.toString()
    * def reg_expected_description2 = '$' + payloads_array[24].regularPrice.toString()
    * def division = payloads_array[23].division
    * def store = payloads_array[23].store
    * def effective_date = parser.parseDate(payloads_array[23].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc2, "division": division, "store": store})

    #Insert Base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailerItem2, "base_item_id": upc2})

    #Produce upsert_price_info in desp for upc1
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[23])
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[24])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[25]
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Given match pricingServiceResponse[0].itemId == trailerItem2
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == ''
    And match pricingServiceResponse[0].store.sellBy == ''
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == payloads_array[24].easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.fsaFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "TRAILER"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.regular.unitPrice == +payloads_array[24].regularPrice
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == +payloads_array[24].regularPrice
    And match pricingServiceResponse[0].store.labelCode == payloads_array[24].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[24].twoTierEligibleFlag

    Then match pricingServiceResponse[1].itemId == upc1
    And match pricingServiceResponse[1].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[1].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[1].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[1].store.orderBy == ""
    And match pricingServiceResponse[1].store.sellBy == ""
    And match pricingServiceResponse[1].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[1].store.feeLinksCd == "0000"
    And match pricingServiceResponse[1].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[1].store.tareWeightCd == "0"
    And match pricingServiceResponse[1].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[1].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[1].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[1].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[1].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[1].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[1].store.upcType == "BASE"
    And match pricingServiceResponse[1].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[1].store.referenceNFor == 2
    And match pricingServiceResponse[1].store.referencePrice == 1.0
    And match pricingServiceResponse[1].store.regular.unitPrice == +payloads_array[23].regularPrice
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse[1].store.regular.nFor.count == 1
    And match pricingServiceResponse[1].store.regular.nFor.price == +payloads_array[23].regularPrice
    And match pricingServiceResponse[1].store.promo.unitPrice  == 3.0
    And match pricingServiceResponse[1].store.promo.defaultPromoDescription == "$3.00"
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[1].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == "2026-05-30"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[1].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == "2024-10-22"
    And match pricingServiceResponse[1].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[1].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[1].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[1].store.promo.nFor.count  == 2
    And match pricingServiceResponse[1].store.promo.nFor.price  == 6.0
    And match pricingServiceResponse[1].store.promo.linkedOfferCode  == payloads_array[23].cpnNo
    And match pricingServiceResponse[1].store.labelCode == payloads_array[23].labelCode
    And match pricingServiceResponse[1].store.twoTierEligibleFlag == payloads_array[23].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc2, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailerItem2})

  @regression
  Scenario: Validate Pricing Service retrieves correct information of a Regional Item by using its base_item_id in the request.
    * def upc = "0087999900462"
    * def clusterCode = payloads_array[26].clusterCode
    * def new_price = payloads_array[26].regularPrice
    * def effective_date = parser.parseDate(payloads_array[26].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": effective_date})

    #Produce REGIONAL_REGULAR in desp
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[26])

    #Produce pricing service call and store Pricing Service response in a variable
    * payloads_array[27].filter.level = 'regional'
    * payloads_array[27].filter.division = null
    * payloads_array[27].filter.store = null
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[27]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].regional.clusterCode == clusterCode
    And match pricingServiceResponse[0].regional.regular.nFor.count == 1
    And match pricingServiceResponse[0].regional.regular.nFor.price == +new_price
    And match pricingServiceResponse[0].regional.regular.unitPrice == +new_price
    And match pricingServiceResponse[0].regional.promo == null
    And match pricingServiceResponse[0].regional.linkedOfferCode == ''
    And match pricingServiceResponse[0].regional.orderByDsc == ''
    And match pricingServiceResponse[0].regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].regional.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].regional.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].regional.upcType == 'BASE'

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": effective_date})

  @regression
  Scenario: Validate Pricing Service retrieves correct information of 2 Regional items by using a base item and trailer item in the request.
    * def upc1 = "0001111018193"
    * def trailerItem1 = '0008339100349'
    * def upc2 = "0085007400566"
    * def trailerItem2 = '0068692444662'
    * def clusterCode = payloads_array[28].clusterCode
    * def new_price1 = payloads_array[28].regularPrice
    * def new_price2 = payloads_array[29].regularPrice
    * def effective_date = parser.parseDate(payloads_array[28].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc1, "clusterCode": clusterCode, "effectiveDate": effective_date})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc2, "clusterCode": clusterCode, "effectiveDate": effective_date})

    #Insert Base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailerItem1, "base_item_id": upc1})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailerItem2, "base_item_id": upc2})

    #Produce REGIONAL_REGULAR calls for both upcs  in desp
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[28])
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[29])


    #Produce pricing service call and store Pricing Service response in a variable
    * payloads_array[30].filter.level = 'regional'
    * payloads_array[30].filter.division = null
    * payloads_array[30].filter.store = null
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[30]
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    #Validate Pricing Service response
    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].regional.clusterCode == clusterCode
    And match pricingServiceResponse[0].regional.regular.nFor.count == 1
    And match pricingServiceResponse[0].regional.regular.nFor.price == +new_price1
    And match pricingServiceResponse[0].regional.regular.unitPrice == +new_price1
    And match pricingServiceResponse[0].regional.promo == null
    And match pricingServiceResponse[0].regional.linkedOfferCode == ''
    And match pricingServiceResponse[0].regional.orderByDsc == 'UNIT'
    And match pricingServiceResponse[0].regional.sellByDsc == 'UNIT'
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].regional.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].regional.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].regional.upcType == 'BASE'

    And match pricingServiceResponse[1].itemId == trailerItem2
    And match pricingServiceResponse[1].regional.clusterCode == clusterCode
    And match pricingServiceResponse[1].regional.regular.nFor.count == 1
    And match pricingServiceResponse[1].regional.regular.nFor.price == +new_price2
    And match pricingServiceResponse[1].regional.regular.unitPrice == +new_price2
    And match pricingServiceResponse[1].regional.promo == null
    And match pricingServiceResponse[1].regional.linkedOfferCode == ''
    And match pricingServiceResponse[1].regional.orderByDsc == ''
    And match pricingServiceResponse[1].regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[1].regional.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[1].regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].regional.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[1].regional.upcType == 'TRAILER'

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc1, "clusterCode": clusterCode, "effectiveDate": effective_date})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc2, "clusterCode": clusterCode, "effectiveDate": effective_date})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailerItem1})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailerItem2})

  @regression
  Scenario: Validate Pricing Service retrieves correct information for Regional Regular prices in case we send two trailer items in the request.
    * def upc1 = '0005465210354'
    * def upc2 = '0007654940049'
    * def trailerItem1 = '0068692433109'
    * def trailerItem2 = '0068692455755'
    * def clusterCode = payloads_array[31].clusterCode
    * def new_price1 = payloads_array[31].regularPrice
    * def new_price2 = payloads_array[32].regularPrice
    * def effective_date = parser.parseDate(payloads_array[31].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc1, "clusterCode": clusterCode, "effectiveDate": effective_date})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc2, "clusterCode": clusterCode, "effectiveDate": effective_date})

    #Insert Base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailerItem1, "base_item_id": upc1})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailerItem2, "base_item_id": upc2})

    #Produce REGIONAL_REGULAR calls for both upcs  in desp
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[31])
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[32])


    #Produce pricing service call and store Pricing Service response in a variable
    * payloads_array[33].filter.level = 'regional'
    * payloads_array[33].filter.division = null
    * payloads_array[33].filter.store = null
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[33]
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    #Validate Pricing Service response
    Then match pricingServiceResponse[0].itemId == trailerItem1
    And match pricingServiceResponse[0].regional.clusterCode == clusterCode
    And match pricingServiceResponse[0].regional.regular.nFor.count == 1
    And match pricingServiceResponse[0].regional.regular.nFor.price == +new_price1
    And match pricingServiceResponse[0].regional.regular.unitPrice == +new_price1
    And match pricingServiceResponse[0].regional.promo == null
    And match pricingServiceResponse[0].regional.linkedOfferCode == ''
    And match pricingServiceResponse[0].regional.orderByDsc == ''
    And match pricingServiceResponse[0].regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].regional.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].regional.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].regional.upcType == 'TRAILER'

    And match pricingServiceResponse[1].itemId == trailerItem2
    And match pricingServiceResponse[1].regional.clusterCode == clusterCode
    And match pricingServiceResponse[1].regional.regular.nFor.count == 1
    And match pricingServiceResponse[1].regional.regular.nFor.price == +new_price2
    And match pricingServiceResponse[1].regional.regular.unitPrice == +new_price2
    And match pricingServiceResponse[1].regional.promo == null
    And match pricingServiceResponse[1].regional.linkedOfferCode == ''
    And match pricingServiceResponse[1].regional.orderByDsc == ''
    And match pricingServiceResponse[1].regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[1].regional.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[1].regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[1].regional.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[1].regional.upcType == 'TRAILER'

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc1, "clusterCode": clusterCode, "effectiveDate": effective_date})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc2, "clusterCode": clusterCode, "effectiveDate": effective_date})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailerItem1})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailerItem2})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH regular price even if labelCode and twotier fields are empty.
    * def upc = "2025052000000"
    * def new_price = payloads_array[34].regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def division = payloads_array[34].division
    * def store = payloads_array[34].store
    * def effective_date = parser.parseDate(payloads_array[34].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[34])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[35]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == payloads_array[34].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[34].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH regular price even if labelCode and twotier fields are null.
    * def upc = "2025052000001"
    * def new_price = payloads_array[36].regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def division = payloads_array[36].division
    * def store = payloads_array[36].store
    * def effective_date = parser.parseDate(payloads_array[36].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * payloads_array[36].twoTierEligibleFlag = null
    * payloads_array[36].labelCode = null

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[36])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[37]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == '#notpresent'
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == '#notpresent'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: POSH - Regular Price using FacilityId field
    * def upc = "2025071500000"
    * def new_price = payloads_array[38].regularPrice
    * def division = payloads_array[38].division
    * def store = payloads_array[38].store
    * def effective_date = parser.parseDate(payloads_array[38].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * remove payloads_array[39].division
    * remove payloads_array[39].store
    * set payloads_array[39].facilityId = '14312'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[38])

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[39]
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == payloads_array[39].facilityId
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 5
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == payloads_array[0].labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == payloads_array[0].twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: POSH - Regular Unit/Unit Price
    * def upc = "2025071500001"
    * def posh_payload = payloads_array[40]
    * def pricing_payload = payloads_array[41]
    * def new_price = posh_payload.regularPrice
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * item_attributes_payload.sell_by = 'unit'

    #Cleaning out the existing data from store_prices and item_attributes tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: POSH - Regular Unit/Weight Price
    * def upc = "2025071500002"
    * def posh_payload = payloads_array[42]
    * def pricing_payload = payloads_array[43]
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * item_attributes_payload.sell_by = 'weight'
    * item_attributes_payload.item_id = upc

    #Cleaning out the existing data from store_prices and item_attributes tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: POSH - Regular Weight/Weight Price
    * def upc = "2025071500003"
    * def posh_payload = payloads_array[44]
    * def pricing_payload = payloads_array[45]
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * item_attributes_payload.order_by = 'weight'
    * item_attributes_payload.sell_by = 'weight'
    * item_attributes_payload.item_id = upc

    #Cleaning out the existing data from store_prices and item_attributes tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with BOGO promo
    * def upc = "2025071500004"
    * def posh_payload = payloads_array[46]
    * def pricing_payload = payloads_array[47]
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(posh_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(posh_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * item_attributes_payload.order_by = 'unit'
    * item_attributes_payload.sell_by = 'unit'
    * item_attributes_payload.item_id = upc

    #Cleaning out the existing data from store_prices and item_attributes tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "BOGO"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.defaultDescription == "$15.00"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.promo.unitPrice  == (+posh_payload.promoPrice/+posh_payload.promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    And match pricingServiceResponse[0].store.promo.defaultDescription == "2 for $15.00"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == "Buy 2 Get 1 Free"
    And match pricingServiceResponse[0].store.promo.quantityLimit  == +posh_payload.maxCpnQty
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.promo.nFor.count  == +posh_payload.promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == +posh_payload.promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == posh_payload.cpnNo
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with MustBuy promo
    * def upc = "2025071500005"
    * def posh_payload = payloads_array[48]
    * def pricing_payload = payloads_array[49]
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(posh_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(posh_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * item_attributes_payload.order_by = 'unit'
    * item_attributes_payload.sell_by = 'unit'
    * item_attributes_payload.item_id = upc

    #Cleaning out the existing data from store_prices and item_attributes tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = pricingServiceCall.response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "MustBuy"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.defaultDescription == "Buy 1 for $17.00"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.promo.unitPrice  == +posh_payload.regularPrice
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    And match pricingServiceResponse[0].store.promo.defaultDescription == "Buy 2 for $45.00"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == "Buy 2 for $45.00 when you buy 2 or more in the same transaction. With card."
    And match pricingServiceResponse[0].store.promo.quantityLimit  == +posh_payload.maxCpnQty
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.promo.nFor.count  == +posh_payload.promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == +posh_payload.promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == posh_payload.cpnNo
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with NET VALUE promo
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * def epc_payload = read('classpath:com/krogerqa/oneppc/data/insert_linked_offer.json')
    * def linked_offer_payload = read('classpath:com/krogerqa/oneppc/data/linked_offer_upsert.json')
    * def posh_payload = payloads_array[50]
    * def pricing_payload = payloads_array[51]
    * def upc = "2025071500010"
    * def linked_offer_cd = '0010000099989'
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(epc_payload.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(linked_offer_payload.cpurExpDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * item_attributes_payload.item_id = upc
    * item_attributes_payload.sell_by = 'unit'
    * epc_payload.emergencyPriceChanges[0].itemId = upc
    * epc_payload.emergencyPriceChanges[0].linkedOffer = linked_offer_cd
    * epc_payload.emergencyPriceChanges[0].store = store
    * epc_payload.emergencyPriceChanges[0].division = division


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', linked_offer_payload)

    #Produce EPC INSERT_LINKED_OFFER event
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', epc_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].store.eventType == "INSERT_LINKED_OFFER"
    When method Post
    Then status 200
    * def pricingServiceResponse = response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "YellowTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.promo.unitPrice ==  +linked_offer_payload.cpurRedPrice1
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == linked_offer_payload.cpurExpDate
    And match pricingServiceResponse[0].store.promo.defaultDescription == "$1.99"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == "$1.99"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.promo.nFor.count  == +linked_offer_payload.cpurRedQty
    And match pricingServiceResponse[0].store.promo.nFor.price  == +linked_offer_payload.cpurRedPrice1
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == linked_offer_payload.cpurCoupon
    And match pricingServiceResponse[0].store.offerCode == linked_offer_payload.cpurCoupon
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with CENTS_OFF promo
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * def epc_payload = read('classpath:com/krogerqa/oneppc/data/insert_linked_offer.json')
    * def linked_offer_payload = read('classpath:com/krogerqa/oneppc/data/linked_offer_upsert.json')
    * def posh_payload = payloads_array[52]
    * def pricing_payload = payloads_array[53]
    * def upc = "2025071500011"
    * def linked_offer_cd = '0010000099990'
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(epc_payload.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(linked_offer_payload.cpurExpDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * item_attributes_payload.item_id = upc
    * item_attributes_payload.sell_by = 'unit'
    * linked_offer_payload.cpurCoupon = linked_offer_cd
    * linked_offer_payload.cpurCentsOff = '0.50'
    * linked_offer_payload.cpurCouponType = 'C'
    * epc_payload.emergencyPriceChanges[0].itemId = upc
    * epc_payload.emergencyPriceChanges[0].linkedOffer = linked_offer_cd
    * epc_payload.emergencyPriceChanges[0].store = store
    * epc_payload.emergencyPriceChanges[0].division = division


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', linked_offer_payload)

    #Produce EPC INSERT_LINKED_OFFER event
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', epc_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].store.eventType == "INSERT_LINKED_OFFER"
    When method Post
    Then status 200
    * def pricingServiceResponse = response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "YellowTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.promo.unitPrice ==  (+posh_payload.regularPrice - +linked_offer_payload.cpurCentsOff)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == linked_offer_payload.cpurExpDate
    And match pricingServiceResponse[0].store.promo.defaultDescription == "$9.50"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == "$9.50"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.promo.nFor.count  == +linked_offer_payload.cpurRedQty
    And match pricingServiceResponse[0].store.promo.nFor.price  == (+posh_payload.regularPrice - +linked_offer_payload.cpurCentsOff)
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == linked_offer_payload.cpurCoupon
    And match pricingServiceResponse[0].store.offerCode == linked_offer_payload.cpurCoupon
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})


  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with PERCENT_OFF promo
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * def epc_payload = read('classpath:com/krogerqa/oneppc/data/insert_linked_offer.json')
    * def linked_offer_payload = read('classpath:com/krogerqa/oneppc/data/linked_offer_upsert.json')
    * def posh_payload = payloads_array[54]
    * def pricing_payload = payloads_array[55]
    * def upc = "2025071500012"
    * def linked_offer_cd = '0010000099991'
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(epc_payload.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(linked_offer_payload.cpurExpDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * item_attributes_payload.item_id = upc
    * item_attributes_payload.sell_by = 'unit'
    * linked_offer_payload.cpurCoupon = linked_offer_cd
    * linked_offer_payload.cpurPcntItems = '0.50'
    * linked_offer_payload.cpurCouponType = 'P'
    * epc_payload.emergencyPriceChanges[0].itemId = upc
    * epc_payload.emergencyPriceChanges[0].linkedOffer = linked_offer_cd
    * epc_payload.emergencyPriceChanges[0].store = store
    * epc_payload.emergencyPriceChanges[0].division = division


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', linked_offer_payload)

    #Produce EPC INSERT_LINKED_OFFER event
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', epc_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].store.eventType == "INSERT_LINKED_OFFER"
    When method Post
    Then status 200
    * def pricingServiceResponse = response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "YellowTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.promo.unitPrice ==  (+posh_payload.regularPrice * +linked_offer_payload.cpurPcntItems)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == linked_offer_payload.cpurExpDate
    And match pricingServiceResponse[0].store.promo.defaultDescription == "$12.50"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == "$12.50"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.promo.nFor.count  == +linked_offer_payload.cpurRedQty
    And match pricingServiceResponse[0].store.promo.nFor.price  == (+posh_payload.regularPrice * +linked_offer_payload.cpurPcntItems)
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == linked_offer_payload.cpurCoupon
    And match pricingServiceResponse[0].store.offerCode == linked_offer_payload.cpurCoupon
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with an EPC INSERT_REGULAR event
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * def epc_payload = read('classpath:com/krogerqa/oneppc/data/insert_regular.json')
    * def posh_payload = payloads_array[56]
    * def pricing_payload = payloads_array[57]
    * def upc = "2025071500013"
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * item_attributes_payload.item_id = upc
    * item_attributes_payload.sell_by = 'unit'
    * epc_payload.emergencyPriceChanges[0].itemId = upc
    * epc_payload.emergencyPriceChanges[0].store = store
    * epc_payload.emergencyPriceChanges[0].division = division


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})


    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce EPC INSERT_REGULAR event
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', epc_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].store.eventType == "INSERT_REGULAR"
    When method Post
    Then status 200
    * def pricingServiceResponse = response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "INSERT_REGULAR"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice ==  epc_payload.emergencyPriceChanges[0].regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price ==  epc_payload.emergencyPriceChanges[0].regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with an EPC INSERT_PROMO event
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * def epc_payload = read('classpath:com/krogerqa/oneppc/data/insert_promo.json')
    * def posh_payload = payloads_array[58]
    * def pricing_payload = payloads_array[59]
    * def upc = "2025071500014"
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(epc_payload.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * item_attributes_payload.item_id = upc
    * item_attributes_payload.sell_by = 'unit'
    * epc_payload.emergencyPriceChanges[0].itemId = upc
    * epc_payload.emergencyPriceChanges[0].store = store
    * epc_payload.emergencyPriceChanges[0].division = division
    * epc_payload.emergencyPriceChanges[0].promoExpirationDate = "2027-12-31"


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})


    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce EPC INSERT_PROMO event
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', epc_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].store.eventType == "INSERT_PROMO"
    When method Post
    Then status 200
    * def pricingServiceResponse = response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "YellowTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "INSERT_PROMO"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice ==  +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.defaultDescription == "$6.00"
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price ==  +posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.promo.unitPrice ==  epc_payload.emergencyPriceChanges[0].promoPrice
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == epc_payload.emergencyPriceChanges[0].promoExpirationDate
    And match pricingServiceResponse[0].store.promo.defaultDescription == "$4.00"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == "$4.00"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.promo.nFor.count  == epc_payload.emergencyPriceChanges[0].promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == epc_payload.emergencyPriceChanges[0].promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == epc_payload.emergencyPriceChanges[0].linkedOffer
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.offerCode == epc_payload.emergencyPriceChanges[0].linkedOffer

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with an EPC INSERT_LINKED_OFFER event
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * def epc_payload = read('classpath:com/krogerqa/oneppc/data/insert_linked_offer.json')
    * def linked_offer_payload = read('classpath:com/krogerqa/oneppc/data/linked_offer_upsert.json')
    * def posh_payload = payloads_array[60]
    * def pricing_payload = payloads_array[61]
    * def upc = "2025071500015"
    * def linked_offer_cd = linked_offer_payload.cpurCoupon
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(epc_payload.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(linked_offer_payload.cpurExpDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * item_attributes_payload.item_id = upc
    * item_attributes_payload.sell_by = 'unit'
    * epc_payload.emergencyPriceChanges[0].itemId = upc
    * epc_payload.emergencyPriceChanges[0].linkedOffer = linked_offer_cd
    * epc_payload.emergencyPriceChanges[0].store = store
    * epc_payload.emergencyPriceChanges[0].division = division


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', linked_offer_payload)

    #Produce EPC INSERT_LINKED_OFFER event
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', epc_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].store.eventType == "INSERT_LINKED_OFFER"
    When method Post
    Then status 200
    * def pricingServiceResponse = response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "YellowTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.promo.unitPrice ==  +linked_offer_payload.cpurRedPrice1
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == linked_offer_payload.cpurExpDate
    And match pricingServiceResponse[0].store.promo.defaultDescription == "$1.99"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == "$1.99"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse[0].store.promo.nFor.count  == +linked_offer_payload.cpurRedQty
    And match pricingServiceResponse[0].store.promo.nFor.price  == +linked_offer_payload.cpurRedPrice1
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == linked_offer_cd
    And match pricingServiceResponse[0].store.offerCode == linked_offer_cd
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd})


  @regression
  Scenario: Validate Pricing service returns the correct information from a POSH item with an EPC DELETE_PROMO event
    * def item_attributes_payload = read('classpath:com/krogerqa/oneppc/data/upsert_item_attributes.json')
    * def epc_payload = read('classpath:com/krogerqa/oneppc/data/delete_promo.json')
    * def posh_payload = payloads_array[62]
    * def pricing_payload = payloads_array[63]
    * def upc = "2025071500016"
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * item_attributes_payload.item_id = upc
    * item_attributes_payload.sell_by = 'unit'
    * epc_payload.emergencyPriceChanges[0].itemId = upc
    * epc_payload.emergencyPriceChanges[0].store = store
    * epc_payload.emergencyPriceChanges[0].division = division
    * epc_payload.emergencyPriceChanges[0].linkedOffer = posh_payload.cpnNo


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})


    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Inserting item attributes for the item into Item_attributes table
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute',{json: item_attributes_payload})

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce EPC DELETE_PROMO event
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', epc_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].store.eventType == "DELETE_PROMO"
    When method Post
    Then status 200
    * def pricingServiceResponse = response
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == item_attributes_payload.order_by
    And match pricingServiceResponse[0].store.sellBy == item_attributes_payload.sell_by
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "DELETE_PROMO"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute',{"item_id": upc})

  @regression
  Scenario: Verify Pricing Service returns 'calculatedReferenceUnitPrice' if available and does not returns for those prices that are not TWOTIER
    * def upc1 = "2025090200000"
    * def upc2 = "2025090200001"
    * def posh_payload_1 = payloads_array[64]
    * def posh_payload_2 = payloads_array[65]
    * def pricing_payload = payloads_array[66]
    * def division = posh_payload_1.division
    * def store = posh_payload_1.store
    * def effective_date = parser.parseDate(posh_payload_1.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_1)
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_2)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload_1.regularPrice
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload_1.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == posh_payload_1.regularPrice
    And match pricingServiceResponse[0].store.orderBy == ""
    And match pricingServiceResponse[0].store.sellBy == ""
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload_1.easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload_1.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload_1.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload_1.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload_1.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload_1.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload_1.referenceNFor
    And match pricingServiceResponse[0].store.referencePrice == +posh_payload_1.referencePriceAmt
    And match pricingServiceResponse[0].store.labelCode == posh_payload_1.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload_1.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.calculatedReferenceUnitPrice == (+posh_payload_1.referencePriceAmt/+posh_payload_1.referenceNFor)

    And match pricingServiceResponse[1].itemId == upc2
    And match pricingServiceResponse[1].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[1].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[1].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[1].store.regular.unitPrice ==  posh_payload_2.regularPrice
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[1].store.regular.nFor.count == +posh_payload_2.regularNFor
    And match pricingServiceResponse[1].store.regular.nFor.price == posh_payload_2.regularPrice
    And match pricingServiceResponse[1].store.orderBy == ""
    And match pricingServiceResponse[1].store.sellBy == ""
    And match pricingServiceResponse[1].store.electronicArticleSurveillanceCd == posh_payload_2.easCd
    And match pricingServiceResponse[1].store.womenInfantChildFlg == posh_payload_2.wicFl
    And match pricingServiceResponse[1].store.feeLinksCd == posh_payload_2.depPluNo
    And match pricingServiceResponse[1].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[1].store.tareWeightCd == posh_payload_2.newTareCd
    And match pricingServiceResponse[1].store.restrictedSaleItemCd == posh_payload_2.rstSlsCd
    And match pricingServiceResponse[1].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[1].store.priceRequiredFlg == posh_payload_2.prcReqFl
    And match pricingServiceResponse[1].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[1].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[1].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[1].store.upcType == "BASE"
    And match pricingServiceResponse[1].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[1].store.labelCode == posh_payload_2.labelCode
    And match pricingServiceResponse[1].store.twoTierEligibleFlag == posh_payload_2.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc2, "division": division, "store": store})

  @regression
  Scenario: Verify Pricing Service returns 'calculatedReferenceUnitPrice' field for all the prices in Posh Message
    * def upc1 = "2025090200002"
    * def upc2 = "2025090200003"
    * def posh_payload_1 = payloads_array[67]
    * def posh_payload_2 = payloads_array[68]
    * def pricing_payload = payloads_array[69]
    * def division = posh_payload_1.division
    * def store = posh_payload_1.store
    * def effective_date = parser.parseDate(posh_payload_1.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_1)
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_2)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload_1.regularPrice
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload_1.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == posh_payload_1.regularPrice
    And match pricingServiceResponse[0].store.orderBy == ""
    And match pricingServiceResponse[0].store.sellBy == ""
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload_1.easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload_1.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload_1.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload_1.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload_1.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload_1.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload_1.referenceNFor
    And match pricingServiceResponse[0].store.referencePrice == +posh_payload_1.referencePriceAmt
    And match pricingServiceResponse[0].store.labelCode == posh_payload_1.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload_1.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.calculatedReferenceUnitPrice == (+posh_payload_1.referencePriceAmt/+posh_payload_1.referenceNFor)

    Then match pricingServiceResponse[1].itemId == upc2
    And match pricingServiceResponse[1].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[1].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[1].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[1].store.regular.unitPrice ==  posh_payload_2.regularPrice
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[1].store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[1].store.regular.nFor.count == +posh_payload_2.regularNFor
    And match pricingServiceResponse[1].store.regular.nFor.price == posh_payload_2.regularPrice
    And match pricingServiceResponse[1].store.orderBy == ""
    And match pricingServiceResponse[1].store.sellBy == ""
    And match pricingServiceResponse[1].store.electronicArticleSurveillanceCd == posh_payload_2.easCd
    And match pricingServiceResponse[1].store.womenInfantChildFlg == posh_payload_2.wicFl
    And match pricingServiceResponse[1].store.feeLinksCd == posh_payload_2.depPluNo
    And match pricingServiceResponse[1].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[1].store.tareWeightCd == posh_payload_2.newTareCd
    And match pricingServiceResponse[1].store.restrictedSaleItemCd == posh_payload_2.rstSlsCd
    And match pricingServiceResponse[1].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[1].store.priceRequiredFlg == posh_payload_2.prcReqFl
    And match pricingServiceResponse[1].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[1].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[1].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[1].store.upcType == "BASE"
    And match pricingServiceResponse[1].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[1].store.referenceNFor == posh_payload_2.referenceNFor
    And match pricingServiceResponse[1].store.referencePrice == +posh_payload_2.referencePriceAmt
    And match pricingServiceResponse[1].store.labelCode == posh_payload_2.labelCode
    And match pricingServiceResponse[1].store.twoTierEligibleFlag == posh_payload_2.twoTierEligibleFlag
    And match pricingServiceResponse[1].store.calculatedReferenceUnitPrice == (+posh_payload_2.referencePriceAmt/+posh_payload_2.referenceNFor)

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc2, "division": division, "store": store})

  @regression
  Scenario: Verify Pricing Service does returns 'calculatedReferenceUnitPrice' field if not present in a current price in Posh Message but returns in future price
    * def upc1 = "2025090200004"
    * def posh_payload_1 = payloads_array[70]
    * def posh_payload_2 = payloads_array[71]
    * def pricing_payload = payloads_array[72]
    * def division = posh_payload_1.division
    * def store = posh_payload_1.store
    * def effective_date = parser.parseDate(posh_payload_1.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_2 = parser.parseDate(posh_payload_2.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_1)
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_2)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].storePrices[1].displayTemplate == "WhiteTag"
    When method Post
    Then status 200
    * def pricingServiceResponse = karate.sort(response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].storePrices[0].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].storePrices[0].price.regular.unitPrice ==  posh_payload_1.regularPrice
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.count == +posh_payload_1.regularNFor
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.price == posh_payload_1.regularPrice
    And match pricingServiceResponse[0].storePrices[0].orderBy == ""
    And match pricingServiceResponse[0].storePrices[0].sellBy == ""
    And match pricingServiceResponse[0].storePrices[0].electronicArticleSurveillanceCd == posh_payload_1.easCd
    And match pricingServiceResponse[0].storePrices[0].womenInfantChildFlg == posh_payload_1.wicFl
    And match pricingServiceResponse[0].storePrices[0].feeLinksCd == posh_payload_1.depPluNo
    And match pricingServiceResponse[0].storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[0].tareWeightCd == posh_payload_1.newTareCd
    And match pricingServiceResponse[0].storePrices[0].restrictedSaleItemCd == posh_payload_1.rstSlsCd
    And match pricingServiceResponse[0].storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].priceRequiredFlg == posh_payload_1.prcReqFl
    And match pricingServiceResponse[0].storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[0].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[0].labelCode == posh_payload_1.labelCode
    And match pricingServiceResponse[0].storePrices[0].twoTierEligibleFlag == posh_payload_1.twoTierEligibleFlag

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].storePrices[1].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date_2
    And match pricingServiceResponse[0].storePrices[1].price.regular.unitPrice ==  posh_payload_2.regularPrice
    And match pricingServiceResponse[0].storePrices[1].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].storePrices[1].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].storePrices[1].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.count == +posh_payload_2.regularNFor
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.price == posh_payload_2.regularPrice
    And match pricingServiceResponse[0].storePrices[1].orderBy == ""
    And match pricingServiceResponse[0].storePrices[1].sellBy == ""
    And match pricingServiceResponse[0].storePrices[1].electronicArticleSurveillanceCd == posh_payload_2.easCd
    And match pricingServiceResponse[0].storePrices[1].womenInfantChildFlg == posh_payload_2.wicFl
    And match pricingServiceResponse[0].storePrices[1].feeLinksCd == posh_payload_2.depPluNo
    And match pricingServiceResponse[0].storePrices[1].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[1].tareWeightCd == posh_payload_2.newTareCd
    And match pricingServiceResponse[0].storePrices[1].restrictedSaleItemCd == posh_payload_2.rstSlsCd
    And match pricingServiceResponse[0].storePrices[1].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].priceRequiredFlg == posh_payload_2.prcReqFl
    And match pricingServiceResponse[0].storePrices[1].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[1].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[1].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[1].referenceNFor == posh_payload_2.referenceNFor
    And match pricingServiceResponse[0].storePrices[1].referencePrice == +posh_payload_2.referencePriceAmt
    And match pricingServiceResponse[0].storePrices[1].labelCode == posh_payload_2.labelCode
    And match pricingServiceResponse[0].storePrices[1].twoTierEligibleFlag == posh_payload_2.twoTierEligibleFlag
    And match pricingServiceResponse[0].storePrices[1].calculatedReferenceUnitPrice == (+posh_payload_2.referencePriceAmt/+posh_payload_2.referenceNFor)

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

  @regression
  Scenario: Verify Pricing Service does returns 'calculatedReferenceUnitPrice' field if not present in a current price in Posh Message but returns in future price
    * def upc1 = "2025090200005"
    * def posh_payload_1 = payloads_array[73]
    * def posh_payload_2 = payloads_array[74]
    * def pricing_payload = payloads_array[75]
    * def division = posh_payload_1.division
    * def store = posh_payload_1.store
    * def effective_date = parser.parseDate(posh_payload_1.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_2 = parser.parseDate(posh_payload_2.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_1)
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_2)

    #Produce pricing service call and store Pricing Service response in a variable
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_payload
    And retry until response[0].storePrices[1].displayTemplate == "WhiteTag"
    When method Post
    Then status 200
    * def pricingServiceResponse = karate.sort(response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].storePrices[0].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].storePrices[0].price.regular.unitPrice ==  posh_payload_1.regularPrice
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.count == +posh_payload_1.regularNFor
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.price == posh_payload_1.regularPrice
    And match pricingServiceResponse[0].storePrices[0].orderBy == ""
    And match pricingServiceResponse[0].storePrices[0].sellBy == ""
    And match pricingServiceResponse[0].storePrices[0].electronicArticleSurveillanceCd == posh_payload_1.easCd
    And match pricingServiceResponse[0].storePrices[0].womenInfantChildFlg == posh_payload_1.wicFl
    And match pricingServiceResponse[0].storePrices[0].feeLinksCd == posh_payload_1.depPluNo
    And match pricingServiceResponse[0].storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[0].tareWeightCd == posh_payload_1.newTareCd
    And match pricingServiceResponse[0].storePrices[0].restrictedSaleItemCd == posh_payload_1.rstSlsCd
    And match pricingServiceResponse[0].storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].priceRequiredFlg == posh_payload_1.prcReqFl
    And match pricingServiceResponse[0].storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[0].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[0].referenceNFor == posh_payload_1.referenceNFor
    And match pricingServiceResponse[0].storePrices[0].referencePrice == +posh_payload_1.referencePriceAmt
    And match pricingServiceResponse[0].storePrices[0].labelCode == posh_payload_1.labelCode
    And match pricingServiceResponse[0].storePrices[0].twoTierEligibleFlag == posh_payload_1.twoTierEligibleFlag
    And match pricingServiceResponse[0].storePrices[0].calculatedReferenceUnitPrice == (+posh_payload_1.referencePriceAmt/+posh_payload_1.referenceNFor)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].storePrices[1].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date_2
    And match pricingServiceResponse[0].storePrices[1].price.regular.unitPrice ==  posh_payload_2.regularPrice
    And match pricingServiceResponse[0].storePrices[1].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].storePrices[1].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].storePrices[1].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.count == +posh_payload_2.regularNFor
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.price == posh_payload_2.regularPrice
    And match pricingServiceResponse[0].storePrices[1].orderBy == ""
    And match pricingServiceResponse[0].storePrices[1].sellBy == ""
    And match pricingServiceResponse[0].storePrices[1].electronicArticleSurveillanceCd == posh_payload_2.easCd
    And match pricingServiceResponse[0].storePrices[1].womenInfantChildFlg == posh_payload_2.wicFl
    And match pricingServiceResponse[0].storePrices[1].feeLinksCd == posh_payload_2.depPluNo
    And match pricingServiceResponse[0].storePrices[1].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[1].tareWeightCd == posh_payload_2.newTareCd
    And match pricingServiceResponse[0].storePrices[1].restrictedSaleItemCd == posh_payload_2.rstSlsCd
    And match pricingServiceResponse[0].storePrices[1].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].priceRequiredFlg == posh_payload_2.prcReqFl
    And match pricingServiceResponse[0].storePrices[1].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[1].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[1].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[1].labelCode == posh_payload_2.labelCode
    And match pricingServiceResponse[0].storePrices[1].twoTierEligibleFlag == posh_payload_2.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

  @regression
  Scenario: Verify Pricing Service does not returns calculatedReferenceUnitPrice if item sent in the request is not Twotier
    * def upc1 = "2025090200006"
    * def posh_payload = payloads_array[76]
    * def pricing_payload = payloads_array[77]
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == posh_payload.regularPrice
    And match pricingServiceResponse[0].store.orderBy == ""
    And match pricingServiceResponse[0].store.sellBy == ""
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

  @regression
  Scenario: Verify Pricing Service returns calculatedReferenceUnitPrice if item sent in the request is Twotier
    * def upc1 = "2025090200007"
    * def posh_payload = payloads_array[78]
    * def pricing_payload = payloads_array[79]
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == posh_payload.regularPrice
    And match pricingServiceResponse[0].store.orderBy == ""
    And match pricingServiceResponse[0].store.sellBy == ""
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.referencePrice == +posh_payload.referencePriceAmt
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.calculatedReferenceUnitPrice == (+posh_payload.referencePriceAmt/+posh_payload.referenceNFor)

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

  @regression
  Scenario: Verify Pricing Service returns 'calculatedReferenceUnitPrice' field only for the items that are two tier and not promo.
    * def upc1 = "2025090200008"
    * def upc2 = "2025090200009"
    * def posh_payload_1 = payloads_array[80]
    * def posh_payload_2 = payloads_array[81]
    * def pricing_payload = payloads_array[82]
    * def division = posh_payload_1.division
    * def store = posh_payload_1.store
    * def effective_date_1 = parser.parseDate(posh_payload_1.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_2 = parser.parseDate(posh_payload_2.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(posh_payload_2.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(posh_payload_2.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_1)
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload_2)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == upc1
    And match pricingServiceResponse[0].storePrices[0].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date_1
    And match pricingServiceResponse[0].storePrices[0].price.regular.unitPrice ==  posh_payload_1.regularPrice
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].storePrices[0].price.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.count == +posh_payload_1.regularNFor
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.price == posh_payload_1.regularPrice
    And match pricingServiceResponse[0].storePrices[0].orderBy == ""
    And match pricingServiceResponse[0].storePrices[0].sellBy == ""
    And match pricingServiceResponse[0].storePrices[0].electronicArticleSurveillanceCd == posh_payload_1.easCd
    And match pricingServiceResponse[0].storePrices[0].womenInfantChildFlg == posh_payload_1.wicFl
    And match pricingServiceResponse[0].storePrices[0].feeLinksCd == posh_payload_1.depPluNo
    And match pricingServiceResponse[0].storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[0].tareWeightCd == posh_payload_1.newTareCd
    And match pricingServiceResponse[0].storePrices[0].restrictedSaleItemCd == posh_payload_1.rstSlsCd
    And match pricingServiceResponse[0].storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].priceRequiredFlg == posh_payload_1.prcReqFl
    And match pricingServiceResponse[0].storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[0].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[0].referenceNFor == posh_payload_1.referenceNFor
    And match pricingServiceResponse[0].storePrices[0].referencePrice == +posh_payload_1.referencePriceAmt
    And match pricingServiceResponse[0].storePrices[0].labelCode == posh_payload_1.labelCode
    And match pricingServiceResponse[0].storePrices[0].twoTierEligibleFlag == posh_payload_1.twoTierEligibleFlag
    And match pricingServiceResponse[0].storePrices[0].calculatedReferenceUnitPrice == (+posh_payload_1.referencePriceAmt/+posh_payload_1.referenceNFor)

    Then match pricingServiceResponse[1].itemId == upc2
    And match pricingServiceResponse[1].storePrices[0].displayTemplate == "YellowTag"
    And match pricingServiceResponse[1].storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[1].storePrices[0].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date_2
    And match pricingServiceResponse[1].storePrices[0].price.regular.unitPrice ==  posh_payload_2.regularPrice
    And match pricingServiceResponse[1].storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER PAIR"
    And match pricingServiceResponse[1].storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "DOLLAR"
    And match pricingServiceResponse[1].storePrices[0].price.regular.equivalizedPriceUnit.amount == posh_payload_2.regularPrice
    And match pricingServiceResponse[1].storePrices[0].price.regular.nFor.count == +posh_payload_2.regularNFor
    And match pricingServiceResponse[1].storePrices[0].price.regular.nFor.price == posh_payload_2.regularPrice
    And match pricingServiceResponse[1].storePrices[0].price.promo.unitPrice == posh_payload_2.promoPrice/posh_payload_2.promoNFor
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[1].storePrices[0].price.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == promo_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[1].storePrices[0].price.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[1].storePrices[0].price.promo.defaultPromoDescription == "$7.75"
    And match pricingServiceResponse[1].storePrices[0].price.promo.quantityLimit == posh_payload_2.maxCpnQty
    And match pricingServiceResponse[1].storePrices[0].price.promo.equivalizedPriceUnit.unit == "PER PAIR"
    And match pricingServiceResponse[1].storePrices[0].price.promo.equivalizedPriceUnit.denomination == "DOLLAR"
    And match pricingServiceResponse[1].storePrices[0].price.promo.equivalizedPriceUnit.amount == posh_payload_2.promoPrice/posh_payload_2.promoNFor
    And match pricingServiceResponse[1].storePrices[0].price.promo.nFor.count == posh_payload_2.promoNFor
    And match pricingServiceResponse[1].storePrices[0].price.promo.nFor.price == posh_payload_2.promoPrice
    And match pricingServiceResponse[1].storePrices[0].price.promo.linkedOfferCode == posh_payload_2.cpnNo
    And match pricingServiceResponse[1].storePrices[0].orderBy == ""
    And match pricingServiceResponse[1].storePrices[0].sellBy == ""
    And match pricingServiceResponse[1].storePrices[0].electronicArticleSurveillanceCd == posh_payload_2.easCd
    And match pricingServiceResponse[1].storePrices[0].womenInfantChildFlg == posh_payload_2.wicFl
    And match pricingServiceResponse[1].storePrices[0].feeLinksCd == posh_payload_2.depPluNo
    And match pricingServiceResponse[1].storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[1].storePrices[0].tareWeightCd == posh_payload_2.newTareCd
    And match pricingServiceResponse[1].storePrices[0].restrictedSaleItemCd == posh_payload_2.rstSlsCd
    And match pricingServiceResponse[1].storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse[1].storePrices[0].priceRequiredFlg == posh_payload_2.prcReqFl
    And match pricingServiceResponse[1].storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[1].storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[1].storePrices[0].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[1].storePrices[0].upcType == "BASE"
    And match pricingServiceResponse[1].storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[1].storePrices[0].labelCode == posh_payload_2.labelCode
    And match pricingServiceResponse[1].storePrices[0].twoTierEligibleFlag == posh_payload_2.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc1, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc2, "division": division, "store": store})

  @regression
  Scenario: Verify Pricing Service returns calculatedReferenceUnitPrice if item sent in the request is Twotier and we use its trailer id
    * def upc = "2025090200010"
    * def trailer_id = "2025090200100"
    * def posh_payload = payloads_array[83]
    * def pricing_payload = payloads_array[84]
    * def division = posh_payload.division
    * def store = posh_payload.store
    * def effective_date = parser.parseDate(posh_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")


    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Insert Base_trailer record
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id":trailer_id, "base_item_id": upc})

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce UPSERT_PRICE_INFO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', posh_payload)

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_payload
    * def pricingServiceResponse = karate.sort(pricingServiceCall.response, x => x.itemId)
    Given karate.log(pricingServiceResponse)

    Then match pricingServiceResponse[0].itemId == trailer_id
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.regular.unitPrice ==  posh_payload.regularPrice
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricingServiceResponse[0].store.regular.nFor.count == +posh_payload.regularNFor
    And match pricingServiceResponse[0].store.regular.nFor.price == posh_payload.regularPrice
    And match pricingServiceResponse[0].store.orderBy == ""
    And match pricingServiceResponse[0].store.sellBy == ""
    And match pricingServiceResponse[0].store.electronicArticleSurveillanceCd == posh_payload.easCd
    And match pricingServiceResponse[0].store.womenInfantChildFlg == posh_payload.wicFl
    And match pricingServiceResponse[0].store.feeLinksCd == posh_payload.depPluNo
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == posh_payload.newTareCd
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == posh_payload.rstSlsCd
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == posh_payload.prcReqFl
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "TRAILER"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == posh_payload.referenceNFor
    And match pricingServiceResponse[0].store.referencePrice == +posh_payload.referencePriceAmt
    And match pricingServiceResponse[0].store.labelCode == posh_payload.labelCode
    And match pricingServiceResponse[0].store.twoTierEligibleFlag == posh_payload.twoTierEligibleFlag
    And match pricingServiceResponse[0].store.calculatedReferenceUnitPrice == (+posh_payload.referencePriceAmt/+posh_payload.referenceNFor)

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id":trailer_id})
