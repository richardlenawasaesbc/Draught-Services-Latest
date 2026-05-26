codeunit 70009 "QIX Sales Order Web Serv Hndl"
{
    // 20160531 QIX-001608 AKB: New Codeunit for processing Beanstream Sales Order Pre-Authorized CC Payment Completion
    // 20160606 QIX-001608 AKB: Add confirmation message upon successuly completion
    //                          Updated for new "Credit Card Provider" fields
    // 20160927 QIX-001608 AKB: Update Sales Order with transaction amount (Deposit Amount Applied)
    // 20161013 QIX-001608 AKB: Integration Credit Card acceptance to create Deposit Entry
    // 20161021 QIX-001608 AKB: Revise function CreatePostDepositEntry() to address potential posting issues
    // 
    // QIX03.01.01 THE 20180427 - Remove Beanstream filter

    Permissions = TableData "NTN Web Order Detail" = rm;
    TableNo = "Sales Header";

    trigger OnRun()
    begin
        grecSalesHeader := Rec;

        grecDepositSetup.Get;

        GetNTNCreditCardProvider(grecSalesHeader."Currency Code");
        CompletePreAuthorizationFromWebService(ShowErrorsEnabled);

        Rec := grecSalesHeader;
    end;

    var
        BeanstreamWebServiceURLTxt: Label 'https://www.beanstream.com/WebService/ProcessTransaction.asmx';
        NamespaceTxt: Label 'http://www.beanstream.com/', Locked = true;
        MissingWebServiceURLErr: Label 'The Beanstream connection URL is not specified in the Credit Card Provider window.';
        grecDepositSetup: Record "QIX Deposit Setup";
        grecNTNWebOrderDetail: Record "NTN Web Order Detail";
        grecNTNCreditCardProvider: Record "NTN Credit Card Provider";
        MissingUsernamePasswordErr: Label 'The Beanstream Username or Password is not configured in the Credit Card Provider window.';
        grecSalesHeader: Record "Sales Header";
        grecBeanstreamLog: Record "QIX Beanstream Transaction Log";
        TraceLogEnabled: Boolean;
        MissingMerchantIDErr: Label 'The Beanstream "Merchant ID" is not configured in the Credit Card Provider "Host Port" window.';
        ShowErrorsEnabled: Boolean;
        InvalidMerchantIDErr: Label 'The Beanstream "Merchant ID" is not configured correctly in the Credit Card Provider "Host Port" window.';
        gtxtTrnApproved: Text;
        gtxtMessageId: Text;
        gtxtMessageText: Text;
        gtxtTrnId: Text;
        gtxtAuthCode: Text;
        gtxtTrnAmount: Text;
        gdectrnAmount: Decimal;
        gtxtTrnDate: Text;
        gdteTrnDate: Date;
        gtimeTrnTime: Time;
        gdtTrnDateTime: DateTime;
        gboltrnApproved: Boolean;
        gtxtErrorType: Text;
        gtxtErrorFields: Text;
        NextEntryNo: Integer;
        gcdeCreditCardType: Code[20];
        gtxtLastErrorText: Text[1024];
        gtxtLastErrorCode: Text[1024];

    procedure CompletePreAuthorizationFromWebService(ShowErrors: Boolean)
    var
        RequestBodyTempBlob: Codeunit "Temp Blob";
    begin
        Clear(RequestBodyTempBlob);

        SendRequestToWebService(RequestBodyTempBlob, ShowErrors);

        Commit;
    end;

    local procedure SendRequestToWebService(var BodyTempBlob: Codeunit "Temp Blob"; ShowErrors: Boolean)
    var
        WebServiceRequestMgt: Codeunit "QIX Beanstream Web Req. Mgt.";
        ResponseInStream: InStream;
        InStream: InStream;
        ResponseOutStream: OutStream;
    begin
        PrepareSOAPRequestBody(BodyTempBlob);

        BodyTempBlob.CreateInStream(InStream);

        with grecNTNCreditCardProvider do
            WebServiceRequestMgt.SetGlobals(InStream, "QIX Beanstream URL", "QIX Beanstream UserName", "QIX Beanstream Password");

        WebServiceRequestMgt.SetTraceMode(TraceLogEnabled);

        if WebServiceRequestMgt.Run then begin
            WebServiceRequestMgt.GetResponseContent(ResponseInStream);

            ReadContentFromResponse(ResponseInStream);

            BodyTempBlob.CreateOutStream(ResponseOutStream);
            CopyStream(ResponseOutStream, ResponseInStream);
        end else
            if ShowErrors then
                WebServiceRequestMgt.ProcessFaultResponse('');
    end;

    local procedure PrepareSOAPRequestBody(var BodyTempBlob: Codeunit "Temp Blob")
    var
        XMLDOMMgt: Codeunit "XML DOM Management";
        RecRef: RecordRef;
        BodyContentInputStream: InStream;
        BodyContentOutputStream: OutStream;
        BodyContentXmlDoc: DotNet XmlDocument;
        EnvelopeXmlNode: DotNet XmlNode;
        CreatedXmlNode: DotNet XmlNode;
        InputXmlNode: DotNet XmlNode;
        TransactionXmlNode: DotNet XmlNode;
        XMLString: Text;
    begin
        BodyTempBlob.CreateInStream(BodyContentInputStream);
        BodyContentXmlDoc := BodyContentXmlDoc.XmlDocument;

        XMLDOMMgt.AddRootElementWithPrefix(BodyContentXmlDoc, 'TransactionProcess', 'tns', NamespaceTxt, EnvelopeXmlNode);

        //Replace with string
        /*
        XMLDOMMgt.AddElementWithPrefix(InputXmlNode,'transaction','','','',TransactionXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'username',grecNTNCreditCardProvider."Beanstream Username",'',CreatedXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'password',grecNTNCreditCardProvider."Beanstream Password",'',CreatedXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'serviceVersion', '1.3','',CreatedXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'merchant_id',grecNTNCreditCardProvider."Beanstream Merchant ID",'',CreatedXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'trnType','PAC','',CreatedXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'trnOrderNumber',grecNTNWebOrderDetail."Web Order No.",'',CreatedXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'trnAmount',FORMAT(grecNTNWebOrderDetail."CC PreAuth Amount",0,'<Standard Format,9><Precision,2:2>'),'',CreatedXmlNode);
        XMLDOMMgt.AddElement(TransactionXmlNode,'adjId',grecNTNWebOrderDetail."CC Transaction ID",'',CreatedXmlNode);
        */

        Clear(XMLString);

        XMLString :=
          '<Transaction>' +
            '<username>' + grecNTNCreditCardProvider."QIX Beanstream UserName" + '</username>' +
            '<password>' + grecNTNCreditCardProvider."QIX Beanstream Password" + '</password>' +
            '<serviceVersion>' + '1.3' + '</serviceVersion>' +
            '<merchant_id>' + grecNTNCreditCardProvider."QIX Beanstream Merchant ID" + '</merchant_id>' +
            '<trnType>' + 'PAC' + '</trnType>' +
            '<trnOrderNumber>' + grecNTNWebOrderDetail."Web Order No." + '</trnOrderNumber>' +
            //'<trnAmount>' + FORMAT(grecNTNWebOrderDetail."CC PreAuth Amount",0,'<Standard Format,9><Precision,2:2>') + '</trnAmount>' +
            '<trnAmount>' + Format(grecSalesHeader."Amount Including VAT", 0, '<Standard Format,9><Precision,2:2>') + '</trnAmount>' +
            '<adjId>' + grecNTNWebOrderDetail."CC Transaction ID" + '</adjId>' +
          '</Transaction>';

        XMLDOMMgt.AddElementWithPrefix(EnvelopeXmlNode, 'input', XMLString, 'tns', NamespaceTxt, InputXmlNode);

        Clear(BodyTempBlob);
        BodyTempBlob.CreateOutStream(BodyContentOutputStream);
        BodyContentXmlDoc.Save(BodyContentOutputStream);

        grecBeanstreamLog.LockTable;
        grecBeanstreamLog.Reset;
        if grecBeanstreamLog.FindLast then
            NextEntryNo := grecBeanstreamLog."Entry No." + 1
        else
            NextEntryNo := 0;

        with grecBeanstreamLog do begin
            Init;
            "Entry No." := NextEntryNo;
            "Document Type" := "Document Type"::Order;
            "Document No." := grecSalesHeader."No.";
            "Account Type" := "Account Type"::Customer;
            "Account No." := grecSalesHeader."Sell-to Customer No.";
            "Merchant ID" := grecNTNCreditCardProvider."QIX Beanstream Merchant ID";
            "Original CC Transaction ID" := grecNTNWebOrderDetail."CC Transaction ID";
            "Payment Amount" := grecSalesHeader."Amount Including VAT";
            "Pre-Authorization Payment Date" := grecNTNWebOrderDetail."Credit Card Pre-Auth Date";
            //"Pre-Authorization Payment Time" := grecNTNWebOrderDetail."Credit Card Pre-Auth Time";
            "Pre-Authorization Amount" := grecNTNWebOrderDetail."CC Pre-Auth Amount";
            RecRef.GetTable(grecBeanstreamLog);
            BodyTempBlob.ToRecordRef(RecRef, grecBeanstreamLog.FieldNo("Outbound Request Message"));
            RecRef.SetTable(grecBeanstreamLog);
            "Reference No." := grecNTNWebOrderDetail."Web Order No.";
            Insert;
        end;

        Commit;

    end;

    local procedure InsertLogEntry(ResponseBodyTempBlob: Codeunit "Temp Blob")
    var
        XMLDocOut: DotNet XmlDocument;
        InStream: InStream;
    begin
        ResponseBodyTempBlob.CreateInStream(InStream);
        XMLDocOut := XMLDocOut.XmlDocument;
        XMLDocOut.Load(InStream);
    end;

    procedure RemoveNamespace(XMLDocIn: DotNet XmlDocument; var XMLDocOut: DotNet XmlDocument)
    var
        XMLStyleSheet: DotNet XmlDocument;
        XslTransform: DotNet XslCompiledTransform;
        writer: DotNet StringWriter;
        nullXsltArgumentList: DotNet XsltArgumentList;
        XMLDom: codeunit "XML DOM Management";
    begin
        // before this function your tag looks like this: <namespace:tagname>sample text</tagname>
        // after this function your tag looks like this: <tagname>sample text</tagname>
        // additionally all namespace references in the head are removed.
        //XslTransform := XslTransform.XslTransform;
        XMLStyleSheet := XMLStyleSheet.XmlDocument;
        XMLStyleSheet.InnerXml(
        '<?xml version="1.0" encoding="UTF-8"?>' +
        '<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">' +
        '<xsl:output method="xml" encoding="UTF-8" />' +
        '<xsl:template match="/">' +
        '<xsl:copy>' +
        '<xsl:apply-templates />' +
        '</xsl:copy>' +
        '</xsl:template>' +
        '<xsl:template match="*">' +
        '<xsl:element name="{local-name()}">' +
        '<xsl:apply-templates select="@* | node()" />' +
        '</xsl:element>' +
        '</xsl:template>' +
        '<xsl:template match="@*">' +
        '<xsl:attribute name="{local-name()}"><xsl:value-of select="."/></xsl:attribute>' +
        '</xsl:template>' +
        '<xsl:template match="text() | processing-instruction() | comment()">' +
        '<xsl:copy />' +
        '</xsl:template>' +
        '</xsl:stylesheet>'
        );
        XslTransform := XslTransform.XslCompiledTransform;
        XslTransform.Load(XMLStyleSheet);

        writer := writer.StringWriter();
        XslTransform.Transform(XMLDocIn, nullXsltArgumentList, writer);
        XMLDocOut := XMLDocOut.XmlDocument;
        XMLDocOut.InnerXml(writer.ToString());
    end;

    local procedure ReadContentFromResponse(ResponseInStream: InStream) ResponseStringText: Text
    var
        XMLDOMMgt: Codeunit "XML DOM Management";
        Trace: Codeunit Trace;
        ResponseXmlDoc: DotNet XmlDocument;
        InnerXmlDoc: DotNet XmlDocument;
        xmlInnerNode: DotNet XmlNode;
        ResponseNodeTxt: Label 'TransactionProcessResult';
        xmlnodelist: DotNet XmlNodeList;
        xmlnode: DotNet XmlNode;
        newxmlnode: DotNet XmlNode;
        TempBlob: Codeunit "Temp Blob";
        RecRef: RecordRef;
        TempBigText: BigText;
        InStr: InStream;
        OutStr: OutStream;
        NodeCount: Integer;
        Index: Integer;
        NodeName: Text;
        InnerNodeCount: Integer;
        TempNodeText: Text;
    begin
        ResponseXmlDoc := ResponseXmlDoc.XmlDocument;
        ResponseXmlDoc.Load(ResponseInStream);

        RemoveNamespace(ResponseXmlDoc, ResponseXmlDoc);
        if TraceLogEnabled then
            Trace.LogXmlDocToTempFile(ResponseXmlDoc, 'RemoveNamespace');

        ResponseStringText := XMLDOMMgt.FindNodeText(ResponseXmlDoc.DocumentElement, ResponseNodeTxt);
        TempNodeText := ResponseXmlDoc.InnerXml;

        //Load Inner XML Document
        TempBigText.AddText(ResponseStringText);
        TempBlob.CreateOutStream(OutStr);
        TempBigText.Write(OutStr);
        TempBlob.CreateInStream(InStr);

        //Update Beanstream Transaction Log
        RecRef.GetTable(grecBeanstreamLog);
        TempBlob.ToRecordRef(RecRef, grecBeanstreamLog.FieldNo("Inbound Response Message"));
        RecRef.SetTable(grecBeanstreamLog);

        InnerXmlDoc := InnerXmlDoc.XmlDocument;
        InnerXmlDoc.Load(InStr);

        if TraceLogEnabled then
            Trace.LogXmlDocToTempFile(InnerXmlDoc, 'InnerXmlDoc');

        //Parse Inner XML Document
        gtxtTrnApproved := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'trnApproved');
        gtxtMessageText := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'messageText');
        gtxtMessageId := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'messageId');
        gtxtErrorType := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'errorType');
        gtxtErrorFields := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'errorFields');

        with grecBeanstreamLog do begin
            "Transaction Approval" := gtxtTrnApproved;
            "Message Text" := gtxtMessageText;
            "Message ID" := gtxtMessageId;
            "Error Type" := gtxtErrorType;
            "Error Fields" := gtxtErrorFields;
            Modify;
        end;

        Evaluate(gboltrnApproved, gtxtTrnApproved);
        if not gboltrnApproved then begin
            case gtxtErrorType of
                'S':
                    Message('Pre-authorized Completion Failed for Sales %1, %2 due to System Error %3 - %4, fields %5.',
                      grecSalesHeader."Document Type", grecSalesHeader."No.", gtxtMessageId, gtxtMessageText, gtxtErrorFields);
                'U':
                    Message('Pre-authorized Completion Failed for Sales %1, %2 due to User Error %3 - %4, fields %5.',
                      grecSalesHeader."Document Type", grecSalesHeader."No.", gtxtMessageId, gtxtMessageText, gtxtErrorFields);
                'N':
                    Message('Pre-authorized Completion Failed for Sales %1, %2 due to error %3 - %4.',
                      grecSalesHeader."Document Type", grecSalesHeader."No.", gtxtMessageId, gtxtMessageText);
                else
                    Message('Pre-authorized Completion Failed for Sales %1, %2 due to error %3 - %4.',
                      grecSalesHeader."Document Type", grecSalesHeader."No.", gtxtMessageId, gtxtMessageText);
            end;

            exit;
        end else begin
            //Parse Approval fields and Update Sales Order Web Order Detail
            gtxtTrnId := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'trnId');
            gtxtAuthCode := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'authCode');

            gtxtTrnAmount := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'trnAmount');
            if gtxtTrnAmount <> '' then
                Evaluate(gdectrnAmount, gtxtTrnAmount)
            else
                gdectrnAmount := 0;

            gtxtTrnDate := XMLDOMMgt.FindNodeText(InnerXmlDoc.DocumentElement, 'trnDate');
            if gtxtTrnDate <> '' then
                Evaluate(gdtTrnDateTime, gtxtTrnDate)
            else
                gdtTrnDateTime := 0DT;

            with grecBeanstreamLog do begin
                "Approval Transaction ID" := gtxtTrnId;
                "Authorization Code" := gtxtAuthCode;
                "Approval Amount" := gdectrnAmount;
                "Payment Date" := DT2Date(gdtTrnDateTime);
                "Payment Time" := DT2Time(gdtTrnDateTime);
                Modify;
            end;

            UpdateWebOrderDetail(grecSalesHeader);

            if not CreatePostDepositEntry then begin
                gtxtLastErrorText := GetLastErrorText;
                Message('Credit Card Deposit Cash Receipt could not be posted.  Error: %1.', gtxtLastErrorText);
            end;

            Message('Pre-authorized Completion for Sales %1, %2 has been successfully completed.' + '\Transaction ID %3.',
              grecSalesHeader."Document Type", grecSalesHeader."No.", gtxtTrnId);

        end;

        /*
        xmlnodelist := InnerXmlDoc.SelectNodes('response/trnApproved');
        IF( xmlnodelist.ToString() <> '') THEN BEGIN
          xmlnode := xmlnodelist.Item(0);
          newxmlnode := InnerXmlDoc.SelectSingleNode('response/messageText');
          TempNodeText := newxmlnode.InnerText;
        
          IF xmlnode.InnerText <> '' THEN BEGIN
            EVALUATE(lboltrnApproved, xmlnode.InnerText);
            IF NOT lboltrnApproved THEN BEGIN
              xmlnodelist := InnerXmlDoc.SelectNodes('response/messageText');
              IF( xmlnodelist.ToString() <> '') THEN BEGIN
                xmlnode := xmlnodelist.Item(0);
                TempNodeText := xmlnode.InnerText;
                ERROR('%1', TempNodeText);
              END;
            END ELSE BEGIN
              //Update Sales Order payment approval status
            END;
          END ELSE
            ERROR('Response node %1 is not valid.',xmlnode.Name);
        END;
        
        IF( xmlnodelist.ToString() <> '') THEN BEGIN
          NodeCount := xmlnodelist.Count;
        
          FOR Index := 0 TO xmlnodelist.Count - 1 DO BEGIN
            xmlnode := xmlnodelist.Item(Index);
            NodeName := xmlnode.Name;
        
            IF xmlnode.HasChildNodes() THEN BEGIN
              CASE xmlnode.Name OF
                'trnApproved':  //0</trnApproved>
                  BEGIN
                    IF xmlnode.InnerText <> '' THEN BEGIN
                      EVALUATE(lboltrnApproved, xmlnode.InnerText);
                      IF NOT lboltrnApproved THEN BEGIN
                      END;
                    END ELSE
                      ERROR('Response node %1 is not valid.',xmlnode.Name);
                  END;
                {
                'response':
                'trnId':  //10000069</trnId>
                'messageId':  //208</messageId>
                'messageText':  //Completion greater than remaining reserve amount.</messageText>
                'trnOrderNumber':  //WEB464902036</trnOrderNumber>
                'authCode':  //</authCode>
                'errorType':  //N</errorType>
                'errorFields':  //</errorFields>
                'responseType':  //T</responseType>
                'trnAmount':  //176.40</trnAmount>
                'trnDate':  //5/26/2016 10:56:14 AM</trnDate>
                'avsProcessed':  //1</avsProcessed>
                'avsId':  //N</avsId>
                'avsResult':  //0</avsResult>
                'avsAddrMatch':  //0</avsAddrMatch>
                'avsPostalMatch':  //0</avsPostalMatch>
                'avsMessage':  //Street address and Postal/ZIP do not match.</avsMessage>
                'cvdId':  //1</cvdId>
                'cardType':  //VI</cardType>
                'trnType':  //PAC</trnType>
                'paymentMethod':  //CC</paymentMethod>
                'ref1':  //</ref1>
                'ref2':  //</ref2>
                'ref3':  //</ref3>
                'ref4':  //</ref4>
                'ref5':  //</ref5>
                }
              ELSE
                //ERROR('Tag not supported.');
              END;
            END;
          END;
        END;
        */

    end;

    procedure SetShowErrors(ShowErrors: Boolean)
    begin
        ShowErrorsEnabled := ShowErrors;
    end;

    procedure SetTraceLog(TraceLog: Boolean)
    begin
        TraceLogEnabled := TraceLog;
    end;

    procedure GetWebServiceURL(): Text[250]
    begin
        exit(BeanstreamWebServiceURLTxt);
    end;

    local procedure GetNTNCreditCardProvider(pcodCurrencyCode: Code[10])
    var
        GLSetup: Record "General Ledger Setup";
        lrecCurrency: Record Currency;
    begin
        GLSetup.Get;
        GLSetup.TestField("LCY Code");

        with grecNTNCreditCardProvider do begin
            Reset;
            //<QIX03.01.01 - Remove Beanstream filter>
            //SETRANGE("Credit Card Company", "Credit Card Company"::Beanstream);
            //<QIX03.01.01>
            SetRange("Currently Use", true);
            if pcodCurrencyCode = '' then
                pcodCurrencyCode := GLSetup."LCY Code";

            SetRange("Beanstream Currency", pcodCurrencyCode);
            if not FindFirst then
                Error('Cannot find %1 record for "Currency Code" %2.', TableName, pcodCurrencyCode);

            if "QIX Beanstream URL" = '' then
                Error(MissingWebServiceURLErr);
            if "QIX Beanstream Merchant ID" = '' then
                Error(MissingMerchantIDErr)
            else
                if StrLen("QIX Beanstream Merchant ID") <> 9 then
                    Error(InvalidMerchantIDErr);

            if ("QIX Beanstream UserName" = '') or ("QIX Beanstream Password" = '') then
                Error(MissingUsernamePasswordErr);
        end;
    end;

    procedure CheckWebOrderDetail(var precSalesHeader: Record "Sales Header"): Boolean
    var
        AuthorizedDateTime: DateTime;
        ExpiredDateTime: DateTime;
    begin
        if not grecNTNWebOrderDetail.Get(precSalesHeader."No.") then
            if ShowErrorsEnabled then
                Error('Sales %1, %2 is not a Web Order.', precSalesHeader."Document Type", precSalesHeader."No.")
            else
                exit;

        with grecNTNWebOrderDetail do begin
            case "CC Transaction Reference No." of
                'PaymentMethod:CC--TransType:PAC':
                    begin
                        if ShowErrorsEnabled then
                            Error('Sales %1, %2 Pre-Authorization Payment has already been completed.', precSalesHeader."Document Type", precSalesHeader."No.")
                        else
                            exit(false);
                    end;

                'PaymentMethod:CC--TransType:Manual':
                    begin
                        Error('Sales %1, %2 has been set to Manual Pre-Authorization Payment.', precSalesHeader."Document Type", precSalesHeader."No.");
                    end;

                'PaymentMethod:CC--TransType:PA':
                    begin
                    end;
                else
                    Error('Sales %1, %2 does not have a Pre-Authorization Payment.', precSalesHeader."Document Type", precSalesHeader."No.");
            end;

            if "CC Authorization Code" = '' then //TEST
                if ShowErrorsEnabled then
                    FieldError("CC Authorization Code")
                else
                    exit(false);

            if "CC Response Code" = '' then //1
                if ShowErrorsEnabled then
                    FieldError("CC Response Code")
                else
                    exit(false);

            if "CC Response Message" <> 'Approved' then
                if ShowErrorsEnabled then
                    FieldError("CC Response Message")
                else
                    exit(false);

            if "CC Transaction ID" = '' then //10000029
                if ShowErrorsEnabled then
                    FieldError("CC Transaction ID")
                else
                    exit(false);

            if StrLen("CC Transaction ID") > 8 then
                if ShowErrorsEnabled then
                    FieldError("CC Transaction ID")
                else
                    exit(false);

            if ("Credit Card Pre-Auth Date" = 0D) then
                if ShowErrorsEnabled then
                    FieldError("Credit Card Pre-Auth Date")
                else
                    exit(false);

            //AuthorizedDateTime := CreateDateTime("Credit Card Pre-Auth Date", "Credit Card Pre-Auth Time");
            AuthorizedDateTime := CreateDateTime("Credit Card Pre-Auth Date", 0T);
            // 72 Hours
            ExpiredDateTime := AuthorizedDateTime + 60000 * 72 * 60;
            if (CurrentDateTime > ExpiredDateTime) then
                if ShowErrorsEnabled then
                    Error('Pre-authorized Payment expired on %1 at %2 for Sales %3, %4.',
                      Format(DT2Date(ExpiredDateTime), 0, '<Standard Format,0>'),
                      Format(DT2Time(ExpiredDateTime), 0, '<Standard Format,0>'),
                      precSalesHeader."Document Type", precSalesHeader."No.")
                else
                    exit(false);

            precSalesHeader.CalcFields("Amount Including VAT");
            if (precSalesHeader."Amount Including VAT" > "CC Pre-Auth Amount") then
                if ShowErrorsEnabled then
                    Error('Sales %1, %2 "%3" of %4 exceeds Pre-Authorization Amount of %5.',
                      precSalesHeader."Document Type", precSalesHeader."No.",
                      precSalesHeader.FieldCaption("Amount Including VAT"), precSalesHeader."Amount Including VAT", "CC Pre-Auth Amount")
                else
                    exit(false);

        end;

        exit(true);
    end;

    local procedure XmlEncode(InStr: Text) OutStr: Text
    var
        InputStrLen: Integer;
        Index: Integer;
    begin
        InputStrLen := StrLen(InStr);
        OutStr := '';

        for Index := 1 to InputStrLen do begin
            case InStr[Index] of
                '<':
                    OutStr += '&lt;';
                '>':
                    OutStr += '&gt;';
                '"':
                    OutStr += '&quot;';
                '''':
                    OutStr += '&apos;';
                '&':
                    OutStr += '&amp;';
                else
                    OutStr += Format(InStr[Index]);
            end;
        end;
    end;

    local procedure UpdateWebOrderDetail(var SalesHeader: Record "Sales Header")
    begin
        if not grecNTNWebOrderDetail.Get(SalesHeader."No.") then
            exit;

        with grecNTNWebOrderDetail do begin
            "CC Authorization Code" := gtxtAuthCode;
            "CC Response Code" := gtxtTrnApproved;
            "CC Response Message" := gtxtMessageText;
            "CC Transaction ID" := gtxtTrnId;
            "CC Transaction Reference No." := 'PaymentMethod:CC--TransType:PAC';

            if gdtTrnDateTime <> 0DT then begin
                "Credit Card Pre-Auth Date" := DT2Date(gdtTrnDateTime);
                //"Credit Card Pre-Auth Time" := DT2Time(gdtTrnDateTime);
            end;

            "CC Pre-Auth Amount" := gdectrnAmount;
            Modify;

            gcdeCreditCardType := "Web Credit Card Type";
        end;
    end;

    procedure SetWebOrderDetailManual(var SalesHeader: Record "Sales Header")
    begin
        if not grecNTNWebOrderDetail.Get(SalesHeader."No.") then
            exit;

        with grecNTNWebOrderDetail do begin

            if "CC Transaction Reference No." = 'PaymentMethod:CC--TransType:PAC' then
                Error('Pre-authorized Payment has already been completed for Sales %1, %2.', SalesHeader."Document Type", SalesHeader."No.");

            "CC Transaction Reference No." := 'PaymentMethod:CC--TransType:Manual';
            Modify;

            Message('Pre-authorized Payment has been set to Manual for Sales %1, %2.', SalesHeader."Document Type", SalesHeader."No.");
        end;
    end;

    local procedure CreatePostDepositEntry(): Boolean
    var
        lrecSalesHeader: Record "Sales Header";
        lrecGenJnlLine: Record "Gen. Journal Line";
        lrecGenJnlLine2: Record "Gen. Journal Line";
        lcdeDepositEntryDocNo: Code[20];
        lintResult: Integer;
        GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        lbolResult: Boolean;
    begin
        //Update Sales Order with transaction amount
        grecSalesHeader.SetHideValidationDialog(true);
        grecSalesHeader.Status := grecSalesHeader.Status::Open;
        grecSalesHeader.Modify;

        lcdeDepositEntryDocNo := gcdeCreditCardType + ' ' + gtxtAuthCode;
        grecSalesHeader.Validate("QIX Deposit Entry", true);
        grecSalesHeader.Validate("QIX Deposit Entry Doc. No.", lcdeDepositEntryDocNo);
        grecSalesHeader.Validate("QIX Deposit Entry Amount", -gdectrnAmount);
        grecSalesHeader.Modify;

        Commit;

        //Release Sales Order & create (indirectly) Cash Receipt Deposit Entry
        lrecSalesHeader := grecSalesHeader;
        CODEUNIT.Run(CODEUNIT::"QIX Release Sales Doc. for CD", grecSalesHeader);
        grecSalesHeader.Get(lrecSalesHeader."Document Type", lrecSalesHeader."No.");

        lintResult := 0;
        lbolResult := false;
        ClearLastError;
        Clear(gtxtLastErrorText);
        Clear(gtxtLastErrorCode);
        Commit;

        //Find & Post Cash Receipt Entry
        lrecGenJnlLine.Reset;
        lrecGenJnlLine.SetRange("Journal Template Name", grecDepositSetup."Journal Template Name");
        lrecGenJnlLine.SetRange("Journal Batch Name", grecDepositSetup."Journal Batch Name");
        lrecGenJnlLine.SetRange("Account Type", lrecGenJnlLine."Account Type"::Customer);
        lrecGenJnlLine.SetRange("Account No.", grecSalesHeader."Bill-to Customer No.");
        lrecGenJnlLine.SetRange("Document Type", lrecGenJnlLine."Document Type"::Payment);
        lrecGenJnlLine.SetRange("Document No.", lcdeDepositEntryDocNo);
        lrecGenJnlLine.SetRange("QIX Sales Order No.", grecSalesHeader."No.");
        lrecGenJnlLine.SetRange("QIX From Sales Order", true);
        if lrecGenJnlLine.FindFirst then begin
            if not lrecGenJnlLine.EmptyLine then begin
                lrecGenJnlLine2.Copy(lrecGenJnlLine);
                lrecGenJnlLine2.SetRecFilter;

                //lbolResult := CODEUNIT.RUN(CODEUNIT::"Gen. Jnl.-Post",lrecGenJnlLine2);
                GenJnlPostLine.RunWithCheck(lrecGenJnlLine2);
                grecSalesHeader.Get(lrecSalesHeader."Document Type", lrecSalesHeader."No.");
                if (grecSalesHeader."QIX Deposit Entry No." <> 0) then
                    lrecGenJnlLine.Delete;

                /*
                gtxtLastErrorText := COPYSTR(GETLASTERRORTEXT, 1, MAXSTRLEN(gtxtLastErrorText));
                gtxtLastErrorCode := COPYSTR(GETLASTERRORCODE, 1, MAXSTRLEN(gtxtLastErrorText));

                IF (gtxtLastErrorText <> '') OR (gtxtLastErrorText <> '') OR (lintResult = 0) THEN
                  MESSAGE('Postin Entry No %1.' +
                          '\The following error occurred during posting.' +
                          '\Error Code: %2' +
                          '\Error Text: %3',
                          lintResult, gtxtLastErrorCode, gtxtLastErrorText);
                */
            end;
        end else begin
            Message('Cash Receipt Journal %1, %2 line could not be found for Sales Order %3.',
              grecDepositSetup."Journal Template Name", grecDepositSetup."Journal Batch Name", grecSalesHeader."No.");
            exit(false);
        end;

        exit(true);

    end;
}

