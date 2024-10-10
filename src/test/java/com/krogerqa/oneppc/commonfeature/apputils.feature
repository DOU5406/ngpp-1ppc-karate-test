Feature: application level common utilities

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()
    * def tes = 10



  Scenario: creating test data
    * def setFacilityID =
          """
             (item) => {
                        var record= [];
                        let timeGap = 0;var payload;
                        var f = calculateFacilityID(item.store,item.division)[0];
                        console.log(f);
                        return f;
              }
          """

    * def createNRecordsForNItems =
          """
             (item) => {
                          var payload;
                          payload = read('classpath:com/krogerqa/oneppc/payloads/upsert_price_info.json');
                          payload.upc = item.upc;
                          payload.division = item.division;
                          payload.store = item.store;
                          payload.regularPrice = item.regularPrice;
                          payload.regularNFor = item.regularNFor;
                          payload.promoPrice = (item.cpnNo != null) ? item.promoPrice : null;
                          payload.promoNFor = (item.cpnNo != null) ? item.promoNFor : null;
                          payload.maxCpnQty = (item.cpnNo != null) ? item.maxCpnQty : null;
                          payload.cpnNo = (item.cpnNo != null) ? item.cpnNo : null;
                          payload.referencePriceAmt = item.referencePriceAmt;
                          payload.loyaltyFlag = item.loyaltyFlag;
                          payload.labelCode = item.labelCode;
                          payload.effDate = item.effDate;
                          payload.promoEffectiveDate = (item.cpnNo != null) ? item.promoEffectiveDate : null;
                          payload.promoExpirationDate = (item.cpnNo != null) ? item.promoExpirationDate : null;
                          payload.untFtrAm = (item.untFtrAm != null) ? untFtrAm : 6;
                          payload.untPrcSizeCd = (item.untPrcSizeCd != null) ? untPrcSizeCd : 'A';
                          payload.untOvdCd = (item.untOvdCd != null) ? untOvdCd : 'A';
                          payload.easCd = (item.easCd != null) ? easCd : null;
                          payload.wicFl = (item.wicFl != null) ? wicFl : 'N';
                          payload.depPluNo = (item.depPluNo != null) ? depPluNo : '0000';
                          payload.detLoyWgtCd = (item.detLoyWgtCd != null) ? detLoyWgtCd : null;
                          payload.prcReqFl = (item.prcReqFl != null) ? prcReqFl : 'N';
                          payload.untOvdCd = (item.itmReqFl != null) ? itmReqFl : 'N';
                          payload.prcReqFl = (item.newTareCd != null) ? newTareCd : '0';
                          payload.rstSlsCd = (item.rstSlsCd != null) ? rstSlsCd : '00';
                          payload.fsaFl = (item.fsaFl != null) ? fsaFl : 'N';
                          return payload;
                      }
          """