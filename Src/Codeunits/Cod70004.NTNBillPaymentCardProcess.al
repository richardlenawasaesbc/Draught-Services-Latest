codeunit 70004 "QIX NTNBillPmtCard Prcess JSON"
{

    Permissions = TableData "Cust. Ledger Entry" = rm;

    trigger OnRun()
    Begin
        gGLSetup.GET;
        gSourceSetup.GET;
        grecDepositSetup.Get;
        WebOrderDoesNotExist := false;
        SalesOrderDoesNotExist := false;

        Case PaymentChargeType OF
            PaymentChargeType::"Charge Card":
                Begin
                    gGLSetup.TestField("Deposit Journal Template Name");
                    gGLSetup.TestField("Deposit Journal Batch Name");
                    gGLSetup.TestField("Deposit Bal. Account Type");
                    gGLSetup.TestField("Deposit Bal. Account No.");
                    ChargeNTNBillPaymentCard();
                End;
            PaymentChargeType::"Charge Sales Order":
                Begin
                    ChargeSalesOrderPaymentCard();
                End;
        End;
    End;

    procedure SetExecutionParameters(var NTNBillPaymentHeaderIn: Record "NTN Bill Payment Header"; NTNBillPaymentChargeTypeIn: Enum "QIX NTN Bill Payment Charge"; ShowErrorsEnabledIn: Boolean; TraceLogEnabledIn: Boolean; LastRecordIn: Boolean)
    begin
        NTNBillPaymentHeader := NTNBillPaymentHeaderIn;
        PaymentChargeType := NTNBillPaymentChargeTypeIn;
        ShowErrorsEnabled := ShowErrorsEnabledIn;
        TraceLogEnabled := TraceLogEnabledIn;
        LastRecord := LastRecordIn;
    end;

    procedure SetSalesOrderExecutionParameters(var SalesHeaderIn: Record "Sales Header"; SalesOrderPaymentChargeTypeIn: Enum "QIX NTN Bill Payment Charge"; ShowErrorsEnabledIn: Boolean; TraceLogEnabledIn: Boolean; LastRecordIn: Boolean)
    begin
        SalesHeader := SalesHeaderIn;
        PaymentChargeType := SalesOrderPaymentChargeTypeIn;
        ShowErrorsEnabled := ShowErrorsEnabledIn;
        TraceLogEnabled := TraceLogEnabledIn;
        LastRecord := LastRecordIn;
        if not grecNTNWebOrderDetail.Get(SalesHeader."No.") then begin
            grecNTNWebOrderDetail.INIT;
            WebOrderDoesNotExist := TRUE;
        end;
    end;

    procedure SetNTNWebOrderDetailExecutionParameters(var NTNWebOrderDetailIn: Record "NTN Web Order Detail"; SalesOrderPaymentChargeTypeIn: Enum "QIX NTN Bill Payment Charge"; ShowErrorsEnabledIn: Boolean; TraceLogEnabledIn: Boolean; LastRecordIn: Boolean)
    begin
        grecNTNWebOrderDetail := NTNWebOrderDetailIn;
        PaymentChargeType := SalesOrderPaymentChargeTypeIn;
        ShowErrorsEnabled := ShowErrorsEnabledIn;
        TraceLogEnabled := TraceLogEnabledIn;
        IF NOT SalesHeader.GET(SalesHeader."Document Type"::Order, grecNTNWebOrderDetail."No.") then begin
            SalesHeader.INIT;
            SalesOrderDoesNotExist := TRUE;
        end;
    end;

    local procedure ChargeNTNBillPaymentCard()
    begin
        IF CheckNTNBillPayment(NTNBillPaymentHeader) THEN BEGIN
            GetNTNCreditCardProvider(NTNBillPaymentHeader."Currency Code");
            CompletePreAuthorizationFromWebService(ShowErrorsEnabled);
        END;
    end;

    local procedure ChargeSalesOrderPaymentCard()
    begin
        IF CheckWebOrderDetail() THEN BEGIN
            GetNTNCreditCardProvider(SalesHeader."Currency Code");
            CompleteSalesOrderPreAuthorizationFromWebService(ShowErrorsEnabled);
        END;
    end;

    procedure CheckNTNBillPayment(var NTNBillPaymentHeader: Record "NTN Bill Payment Header"): Boolean
    var
        AuthorizedDateTime: DateTime;
        ExpiredDateTime: DateTime;
    begin
        case NTNBillPaymentHeader."CC Transaction Reference No." of
            'PaymentMethod:CC--TransType:PAC':
                begin
                    Error('NTN Bill Payment %1 Pre-Authorization Payment has already been completed.', NTNBillPaymentHeader."No.")
                end;

            'PaymentMethod:CC--TransType:Manual':
                begin
                    Error('NTN Bill Payment %1 has been set to Manual Pre-Authorization Payment.', NTNBillPaymentHeader."No.");
                end;

            'PaymentMethod:CC--TransType:PA':
                begin
                end;
            else
                Error('Sales Order %1 does not have a Pre-Authorization Payment.', NTNBillPaymentHeader."No.");
        end;

        if NTNBillPaymentHeader."CC Authorization Code" = '' then //TEST
            NTNBillPaymentHeader.FieldError("CC Authorization Code");

        if NTNBillPaymentHeader."CC Response Code" = '' then //1
            NTNBillPaymentHeader.FieldError("CC Response Code");

        if NTNBillPaymentHeader."CC Response Message" <> 'Approved' then
            NTNBillPaymentHeader.FieldError("CC Response Message");

        if NTNBillPaymentHeader."CC Transaction ID" = '' then //10000029
            NTNBillPaymentHeader.FieldError("CC Transaction ID");

        if StrLen(NTNBillPaymentHeader."CC Transaction ID") > 8 then
            NTNBillPaymentHeader.FieldError("CC Transaction ID");

        if (NTNBillPaymentHeader."Payment Date" = 0D) then
            NTNBillPaymentHeader.FieldError("Payment Date");

        AuthorizedDateTime := CreateDateTime(NTNBillPaymentHeader."Payment Date", NTNBillPaymentHeader."Payment Time");
        // 72 Hours
        ExpiredDateTime := AuthorizedDateTime + 60000 * 72 * 60;
        if (CurrentDateTime > ExpiredDateTime) then
            Error('Pre-authorized Payment expired on %1 at %2 for NTN Bill Payment %3.',
              Format(DT2Date(ExpiredDateTime), 0, '<Standard Format,0>'),
              Format(DT2Time(ExpiredDateTime), 0, '<Standard Format,0>'),
              NTNBillPaymentHeader."No.");

        if (NTNBillPaymentHeader.Amount > NTNBillPaymentHeader."Pre-Auth Amount") then
            Error('NTN Bill Payment %1 "%2" of %3 exceeds Pre-Authorization Amount of %4.',
                NTNBillPaymentHeader."No.",
                NTNBillPaymentHeader.FieldCaption(Amount),
                NTNBillPaymentHeader.Amount,
                NTNBillPaymentHeader."Pre-Auth Amount");
        exit(true);
    end;

    //procedure CheckWebOrderDetail(var precSalesHeader: Record "Sales Header"): Boolean
    procedure CheckWebOrderDetail(): Boolean
    var
        AuthorizedDateTime: DateTime;
        ExpiredDateTime: DateTime;
    begin
        //if not grecNTNWebOrderDetail.Get(precSalesHeader."No.") then
        //    Error('Sales %1, %2 is not a Web Order.', precSalesHeader."Document Type", precSalesHeader."No.");
        IF WebOrderDoesNotExist then
            Error('Sales Order %1 is not a Web Order.', grecNTNWebOrderDetail."No.");

        grecNTNWebOrderDetail.TestField("QIX Card Charged", FALSE);

        with grecNTNWebOrderDetail do begin
            case grecNTNWebOrderDetail."CC Transaction Reference No." of
                'PaymentMethod:CC--TransType:PAC':
                    begin
                        Error('Sales Order %1 Pre-Authorization Payment has already been completed.', grecNTNWebOrderDetail."No.");
                    end;
                'PaymentMethod:CC--TransType:Manual':
                    begin
                        Error('Sales Order %1 has been set to Manual Pre-Authorization Payment.', grecNTNWebOrderDetail."No.");
                    end;
                'PaymentMethod:CC--TransType:PA':
                    begin
                    end;
                else
                    Error('Sales Order %1 does not have a Pre-Authorization Payment.', grecNTNWebOrderDetail."No.");
            end;

            if grecNTNWebOrderDetail."CC Authorization Code" = '' then //TEST
                grecNTNWebOrderDetail.FieldError("CC Authorization Code");

            if grecNTNWebOrderDetail."CC Response Code" = '' then //1
                FieldError("CC Response Code");

            if grecNTNWebOrderDetail."CC Response Message" <> 'Approved' then
                grecNTNWebOrderDetail.FieldError("CC Response Message");

            if grecNTNWebOrderDetail."CC Transaction ID" = '' then //10000029
                grecNTNWebOrderDetail.FieldError("CC Transaction ID");

            if StrLen(grecNTNWebOrderDetail."CC Transaction ID") > 8 then
                grecNTNWebOrderDetail.FieldError("CC Transaction ID");

            if (grecNTNWebOrderDetail."Credit Card Pre-Auth Date" = 0D) then
                FieldError(grecNTNWebOrderDetail."Credit Card Pre-Auth Date");

            //AuthorizedDateTime := CreateDateTime("Credit Card Pre-Auth Date", "Credit Card Pre-Auth Time");
            AuthorizedDateTime := CreateDateTime(grecNTNWebOrderDetail."Credit Card Pre-Auth Date", 0T);
            // 72 Hours
            ExpiredDateTime := AuthorizedDateTime + 60000 * 72 * 60;
            if (CurrentDateTime > ExpiredDateTime) then
                Error('Pre-authorized Payment expired on %1 at %2 for Sales Order %3.',
                  Format(DT2Date(ExpiredDateTime), 0, '<Standard Format,0>'),
                  Format(DT2Time(ExpiredDateTime), 0, '<Standard Format,0>'),
                  grecNTNWebOrderDetail."No.");

            IF NOT SalesOrderDoesNotExist then Begin
                SalesHeader.CalcFields("Amount Including VAT");
                if (SalesHeader."Amount Including VAT" > "CC Pre-Auth Amount") then
                    Error('Sales %1, %2 "%3" of %4 exceeds Pre-Authorization Amount of %5.',
                      SalesHeader."Document Type",
                      SalesHeader."No.",
                      SalesHeader.FieldCaption("Amount Including VAT"),
                      SalesHeader."Amount Including VAT",
                      grecNTNWebOrderDetail."CC Pre-Auth Amount");
            End;
        end;

        Exit(true);
    End;

    local procedure GetNTNCreditCardProvider(pcodCurrencyCode: Code[10])
    var
        GLSetup: Record "General Ledger Setup";
        lrecCurrency: Record Currency;
    begin
        GLSetup.Get;
        GLSetup.TestField("LCY Code");

        grecNTNCreditCardProvider.Reset;
        grecNTNCreditCardProvider.SetRange("Currently Use", true);
        if pcodCurrencyCode = '' then
            pcodCurrencyCode := GLSetup."LCY Code";

        grecNTNCreditCardProvider.SetRange("Beanstream Currency", pcodCurrencyCode);
        if not grecNTNCreditCardProvider.FindFirst then
            Error('Cannot find %1 record for "Currency Code" %2.', grecNTNCreditCardProvider.TableName, pcodCurrencyCode);

        if grecNTNCreditCardProvider."QIX Bambora URL" = '' then
            Error(MissingWebServiceURLErr);

        if grecNTNCreditCardProvider."QIX Bambora PVC Operation" = '' then
            Error(MissingWebServicePVCErr);

        if grecNTNCreditCardProvider."QIX Bambora Passcode" = '' then
            Error(MissingPassCodeErr);
    end;

    procedure CompletePreAuthorizationFromWebService(ShowErrors: Boolean)
    var
        RequestBodyTempBlob: Codeunit "Temp Blob";
    begin
        Clear(RequestBodyTempBlob);
        //RequestURL := StrSubstNo('https://api.na.bambora.com/v1/payments/%1/completions', NTNBillPaymentHeader."Web Transaction No.");
        RequestURL := StrSubstNo(grecNTNCreditCardProvider."QIX Bambora URL" + grecNTNCreditCardProvider."QIX Bambora PVC Operation", NTNBillPaymentHeader."Web Transaction No.");

        SendRequestToWebService(RequestBodyTempBlob, ShowErrors);

        Commit;
    end;

    procedure CompleteSalesOrderPreAuthorizationFromWebService(ShowErrors: Boolean)
    var
        RequestBodyTempBlob: Codeunit "Temp Blob";
    begin
        Clear(RequestBodyTempBlob);
        //RequestURL := StrSubstNo('https://api.na.bambora.com/v1/payments/%1/completions', NTNBillPaymentHeader."Web Transaction No.");
        RequestURL := StrSubstNo(grecNTNCreditCardProvider."QIX Bambora URL" + grecNTNCreditCardProvider."QIX Bambora PVC Operation", grecNTNWebOrderDetail."CC Transaction ID");

        SalesOrderSendRequestToWebService(RequestBodyTempBlob, ShowErrors);

        Commit;
    end;

    local procedure SendRequestToWebService(var BodyTempBlob: Codeunit "Temp Blob"; ShowErrors: Boolean)
    var
        JSONBuffer: Record "JSON Buffer" temporary;
        WebServiceRequestMgt: Codeunit "DS Http Web Request Mgt.";
        Trace: Codeunit Trace;
        HttpStatusCode: DotNet HttpStatusCode;
        ResponseHeaders: DotNet NameValueCollection;
        ResponseStream: DotNet SystemIOStreamDotNet;
        StreamReader: DotNet SystemIOStreamReaderDotNet;
        ServicePointManagerDotNet: DotNet ServicePointManagerDotNet;
        SecurityProtocolTypeDotNet: DotNet SecurityProtocolTypeDotNet;
        JSONRequestBody: Text;
        AmountInText: Text;
        ResponseBodyText: Text;
        RecRef: RecordRef;
    begin
        ServicePointManagerDotNet.SecurityProtocol := SecurityProtocolTypeDotNet.Tls12;

        WebServiceRequestMgt.Initialize(RequestURL);
        WebServiceRequestMgt.SetMethod('POST');
        WebServiceRequestMgt.SetContentType('application/json');
        WebServiceRequestMgt.SetReturnType('application/json');
        WebServiceRequestMgt.AddHeader('Authorization', StrSubstNo('Passcode %1', grecNTNCreditCardProvider."QIX Bambora Passcode"));
        IF NTNBillPaymentHeader."Pre-Auth Amount" > NTNBillPaymentHeader.Amount THEN
            AmountInText := FORMAT(NTNBillPaymentHeader.Amount, 0, '<Precision,2:2><Standard Format,0>')
        ELSE
            AmountInText := FORMAT(NTNBillPaymentHeader."Pre-Auth Amount", 0, '<Precision,2:2><Standard Format,0>');
        AmountInText := DELCHR(AmountInText, '=', ',');
        JSONRequestBody := StrSubstNo('{"amount": %1}', AmountInText);

        WebServiceRequestMgt.AddBodyAsText(JSONRequestBody);
        WebServiceRequestMgt.SetTraceLogEnabled(TraceLogEnabled);
        WebServiceRequestMgt.DisableUI();
        WebServiceRequestMgt.DSGetResponse(ResponseStream, HttpStatusCode, ResponseHeaders, ResponseBodyText);
        StatusText := HttpStatusCode.ToString();

        CreateBeanStreamLog(BodyTempBlob);  // Has Commit

        JSONBuffer.ReadFromText(ResponseBodyText);
        JSONBuffer.GetPropertyValue(gPaymentTransactionID, 'id');
        JSONBuffer.GetPropertyValue(gPaymentTransactionApproved, 'approved');
        JSONBuffer.GetPropertyValue(gtxtMessageText, 'message');
        JSONBuffer.GetPropertyValue(gPaymentAuthCode, 'auth_code');
        JSONBuffer.GetPropertyValue(gPaymentTransactionReferentNo, 'type');
        JSONBuffer.GetPropertyValue(gtxtMessageId, 'message_id');
        JSONBuffer.GetPropertyValue(gtxtMessageText, 'message');
        JSONBuffer.GetPropertyValue(gtxtTrnAmount, 'amount');
        JSONBuffer.GetPropertyValue(gTxtTrnDateTime, 'created');

        IF Evaluate(gdectrnAmount, gtxtTrnAmount) THEN;

        RecRef.GetTable(grecBeanstreamLog);
        BodyTempBlob.ToRecordRef(RecRef, grecBeanstreamLog.FieldNo("Inbound Response Message"));
        RecRef.SetTable(grecBeanstreamLog);

        with grecBeanstreamLog do begin
            "Transaction Approval" := gPaymentTransactionApproved;
            "Message Text" := gtxtMessageText;
            "Message ID" := gtxtMessageId;
            "Approval Transaction ID" := gPaymentTransactionID;
            "Authorization Code" := gPaymentAuthCode;
            "Approval Amount" := gdectrnAmount;
            GetTransactionDateTime(gTxtTrnDateTime, "Payment Date", "Payment Time");
            Modify;
            COMMIT; // To save this information from Response
        end;

        if TraceLogEnabled then
            Trace.LogTextToTempFile(ResponseBodyText, 'Response_' + format(gPaymentTransactionID) + '.txt');

        IF gPaymentTransactionApproved <> '1' then begin
            Error('Pre-authorized Completion Failed for NTN Bill Payment Card %1 due to error %2 - %3.',
                  NTNBillPaymentHeader."No.",
                  gtxtMessageId,
                  gtxtMessageText);
        end else begin
            UpdateNTNBillPaymentHeader();
            if not CreateDeposit then begin
                gtxtLastErrorText := GetLastErrorText;
                Error('Credit Card Deposit Cash Receipt could not be posted.  Error %1.', gtxtLastErrorText);
            end;
            IF ShowErrorsEnabled then
                Message('Pre-authorized Completion for NTN Bill Payment Card %1 has been successfully completed.' +
                        '\Transaction ID %2.',
                        NTNBillPaymentHeader."No.",
                        gPaymentTransactionID);
        end;
    end;

    local procedure SalesOrderSendRequestToWebService(var BodyTempBlob: Codeunit "Temp Blob"; ShowErrors: Boolean)
    var
        JSONBuffer: Record "JSON Buffer" temporary;
        WebServiceRequestMgt: Codeunit "DS Http Web Request Mgt.";
        Trace: Codeunit Trace;
        HttpStatusCode: DotNet HttpStatusCode;
        ResponseHeaders: DotNet NameValueCollection;
        ResponseStream: DotNet SystemIOStreamDotNet;
        StreamReader: DotNet SystemIOStreamReaderDotNet;
        ServicePointManagerDotNet: DotNet ServicePointManagerDotNet;
        SecurityProtocolTypeDotNet: DotNet SecurityProtocolTypeDotNet;
        JSONRequestBody: Text;
        AmountInText: Text;
        ResponseBodyText: Text;
        RecRef: RecordRef;
    begin
        //ServicePointManagerDotNet.SecurityProtocol := SecurityProtocolTypeDotNet.Tls12;

        WebServiceRequestMgt.Initialize(RequestURL);
        WebServiceRequestMgt.SetMethod('POST');
        WebServiceRequestMgt.SetContentType('application/json');
        WebServiceRequestMgt.SetReturnType('application/json');
        WebServiceRequestMgt.AddHeader('Authorization', StrSubstNo('Passcode %1', grecNTNCreditCardProvider."QIX Bambora Passcode"));
        AmountInText := FORMAT(grecNTNWebOrderDetail."CC Pre-Auth Amount", 0, '<Precision,2:2><Standard Format,0>');
        AmountInText := DELCHR(AmountInText, '=', ',');
        JSONRequestBody := StrSubstNo('{"amount": %1}', AmountInText);

        WebServiceRequestMgt.AddBodyAsText(JSONRequestBody);
        WebServiceRequestMgt.SetTraceLogEnabled(TraceLogEnabled);
        WebServiceRequestMgt.DisableUI();
        WebServiceRequestMgt.DSGetResponse(ResponseStream, HttpStatusCode, ResponseHeaders, ResponseBodyText);
        StatusText := HttpStatusCode.ToString();

        SalesOrderCreateBeanStreamLog(BodyTempBlob);  // Has Commit

        JSONBuffer.ReadFromText(ResponseBodyText);
        JSONBuffer.GetPropertyValue(gPaymentTransactionID, 'id');
        JSONBuffer.GetPropertyValue(gPaymentTransactionApproved, 'approved');
        JSONBuffer.GetPropertyValue(gtxtMessageText, 'message');
        JSONBuffer.GetPropertyValue(gPaymentAuthCode, 'auth_code');
        JSONBuffer.GetPropertyValue(gPaymentTransactionReferentNo, 'type');
        JSONBuffer.GetPropertyValue(gtxtMessageId, 'message_id');
        JSONBuffer.GetPropertyValue(gtxtMessageText, 'message');
        JSONBuffer.GetPropertyValue(gtxtTrnAmount, 'amount');
        JSONBuffer.GetPropertyValue(gTxtTrnDateTime, 'created');

        IF Evaluate(gdectrnAmount, gtxtTrnAmount) THEN;

        RecRef.GetTable(grecBeanstreamLog);
        BodyTempBlob.ToRecordRef(RecRef, grecBeanstreamLog.FieldNo("Inbound Response Message"));
        RecRef.SetTable(grecBeanstreamLog);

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
            "Document No." := grecNTNWebOrderDetail."Web Order No.";
            "Account Type" := "Account Type"::Customer;
            "Account No." := SalesHeader."Sell-to Customer No.";
            "Merchant ID" := grecNTNCreditCardProvider."QIX Beanstream Merchant ID";
            "Original CC Transaction ID" := grecNTNWebOrderDetail."CC Transaction ID";
            "Payment Amount" := grecNTNWebOrderDetail."CC Pre-Auth Amount";
            "Pre-Authorization Payment Date" := grecNTNWebOrderDetail."Credit Card Pre-Auth Date";
            "Pre-Authorization Amount" := grecNTNWebOrderDetail."CC Pre-Auth Amount";
            RecRef.GetTable(grecBeanstreamLog);
            BodyTempBlob.ToRecordRef(RecRef, grecBeanstreamLog.FieldNo("Outbound Request Message"));
            RecRef.SetTable(grecBeanstreamLog);
            "Reference No." := grecNTNWebOrderDetail."Web Order No.";
            "Transaction Approval" := gPaymentTransactionApproved;
            "Message Text" := gtxtMessageText;
            "Message ID" := gtxtMessageId;
            "Error Type" := gtxtErrorType;
            "Error Fields" := CopyStr(gtxtMessageText, 1, MaxStrLen("Error Fields"));
            "Approval Transaction ID" := gPaymentTransactionID;
            "Authorization Code" := gPaymentAuthCode;
            "Approval Amount" := gdectrnAmount;
            GetTransactionDateTime(gTxtTrnDateTime, "Payment Date", "Payment Time");
            Insert;
            COMMIT; // To save this information from Response
        end;

        if TraceLogEnabled then
            Trace.LogTextToTempFile(ResponseBodyText, 'SOResponse_' + format(gPaymentTransactionID) + '.txt');

        IF gPaymentTransactionApproved <> '1' then begin
            Error('Pre-authorized Completion Failed for Sales Order %1 due to error %2 - %3.',
                  grecNTNWebOrderDetail."Web Order No.",
                  gtxtMessageId,
                  gtxtMessageText);
        end else begin
            UpdateWebOrderDetail();
            if not CreatePostDepositEntry then begin
                gtxtLastErrorText := GetLastErrorText;
                Error('Credit Card Deposit Cash Receipt could not be posted.  Error %1.', gtxtLastErrorText);
            end;
            IF ShowErrorsEnabled then
                Message('Pre-authorized Completion for Sales Order Payment Card %1 has been completed successfully.' +
                        '\Transaction ID %2.',
                        grecNTNWebOrderDetail."Web Order No.",
                        gPaymentTransactionID);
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
        FinancialManagementProc: Codeunit "QIX Custom Procedures";
        lbolResult: Boolean;
    begin
        //Update Sales Order with transaction amount
        SalesHeader.SetHideValidationDialog(true);
        SalesHeader.Status := SalesHeader.Status::Open;
        SalesHeader.Modify;

        //lcdeDepositEntryDocNo := gcdeCreditCardType + ' ' + gPaymentAuthCode;
        lcdeDepositEntryDocNo := gcdeCreditCardType + FORMAT(gPaymentTransactionID);
        SalesHeader.Validate("QIX Deposit Entry", true);
        SalesHeader.Validate("QIX Deposit Entry Doc. No.", lcdeDepositEntryDocNo);
        SalesHeader.Validate("QIX Deposit Entry Amount", -gdectrnAmount);
        SalesHeader.Modify;

        Commit;

        //Release Sales Order & create (indirectly) Cash Receipt Deposit Entry
        lrecSalesHeader := SalesHeader;
        CODEUNIT.Run(CODEUNIT::"QIX Release Sales Doc. for CD", SalesHeader);
        SalesHeader.Get(lrecSalesHeader."Document Type", lrecSalesHeader."No.");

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
        lrecGenJnlLine.SetRange("Account No.", SalesHeader."Bill-to Customer No.");
        lrecGenJnlLine.SetRange("Document Type", lrecGenJnlLine."Document Type"::Payment);
        lrecGenJnlLine.SetRange("Document No.", lcdeDepositEntryDocNo);
        lrecGenJnlLine.SetRange("QIX Sales Order No.", SalesHeader."No.");
        lrecGenJnlLine.SetRange("QIX From Sales Order", true);
        if lrecGenJnlLine.FindFirst then begin
            if not lrecGenJnlLine.EmptyLine then begin
                lrecGenJnlLine2.Copy(lrecGenJnlLine);
                lrecGenJnlLine2.SetRecFilter;

                //lbolResult := CODEUNIT.RUN(CODEUNIT::"Gen. Jnl.-Post",lrecGenJnlLine2);
                GenJnlPostLine.RunWithCheck(lrecGenJnlLine2);

                if lrecGenJnlLine."QIX Deposit" then begin
                    lrecGenJnlLine."System-Created Entry" := true;
                    GenJnlPostLine.ContinuePosting(lrecGenJnlLine);
                    FinancialManagementProc.GenJnlPostLine_PostCustDeposit(lrecGenJnlLine, GenJnlPostLine);
                    GenJnlPostLine.FinishPosting(lrecGenJnlLine);
                end;

                SalesHeader.Get(lrecSalesHeader."Document Type", lrecSalesHeader."No.");
                if (SalesHeader."QIX Deposit Entry No." <> 0) then
                    lrecGenJnlLine.Delete;
            end;
        end else begin
            Error('Cash Receipt Journal %1, %2 line could not be found for Sales Order %3.',
              grecDepositSetup."Journal Template Name", grecDepositSetup."Journal Batch Name", SalesHeader."No.");
            exit(false);
        end;
        exit(true);
    end;

    local procedure CreateBeanStreamLog(var BodyTempBlob: Codeunit "Temp Blob")
    var
        RecRef: RecordRef;
    begin
        grecBeanstreamLog.LockTable;
        grecBeanstreamLog.Reset;
        if grecBeanstreamLog.FindLast then
            NextEntryNo := grecBeanstreamLog."Entry No." + 1
        else
            NextEntryNo := 0;

        with grecBeanstreamLog do begin
            Init;
            "Entry No." := NextEntryNo;
            "Document Type" := "Document Type"::" ";
            "Document No." := NTNBillPaymentHeader."No.";
            "Account Type" := "Account Type"::Customer;
            "Account No." := NTNBillPaymentHeader."Customer No.";
            "Merchant ID" := grecNTNCreditCardProvider."QIX Beanstream Merchant ID";
            "Original CC Transaction ID" := NTNBillPaymentHeader."Web Transaction No.";
            "Payment Amount" := NTNBillPaymentHeader.Amount;
            "Pre-Authorization Payment Date" := NTNBillPaymentHeader."Payment Date";
            "Pre-Authorization Payment Time" := NTNBillPaymentHeader."Payment Time";
            "Pre-Authorization Amount" := NTNBillPaymentHeader."Pre-Auth Amount";
            RecRef.GetTable(grecBeanstreamLog);
            BodyTempBlob.ToRecordRef(RecRef, grecBeanstreamLog.FieldNo("Outbound Request Message"));
            RecRef.SetTable(grecBeanstreamLog);
            "Reference No." := NTNBillPaymentHeader."QIX Pmt CC Transaction ID";
            Insert;
        end;
        Commit;
    end;

    local procedure SalesOrderCreateBeanStreamLog(var BodyTempBlob: Codeunit "Temp Blob")
    var
        RecRef: RecordRef;
    begin
        grecBeanstreamLog.LockTable;
        grecBeanstreamLog.Reset;
        if grecBeanstreamLog.FindLast then
            NextEntryNo := grecBeanstreamLog."Entry No." + 1
        else
            NextEntryNo := 0;

        with grecBeanstreamLog do begin
            Init;
            "Entry No." := NextEntryNo;
            "Document Type" := "Document Type"::" ";
            "Document No." := SalesHeader."No.";
            "Account Type" := "Account Type"::Customer;
            "Account No." := SalesHeader."Sell-To Customer No.";
            "Merchant ID" := grecNTNCreditCardProvider."QIX Beanstream Merchant ID";
            "Original CC Transaction ID" := grecNTNWebOrderDetail."CC Transaction ID";
            "Payment Amount" := grecNTNWebOrderDetail."CC Pre-Auth Amount";
            "Pre-Authorization Payment Date" := grecNTNWebOrderDetail."Web Date Posted";
            "Pre-Authorization Amount" := grecNTNWebOrderDetail."CC Pre-Auth Amount";
            RecRef.GetTable(grecBeanstreamLog);
            BodyTempBlob.ToRecordRef(RecRef, grecBeanstreamLog.FieldNo("Outbound Request Message"));
            RecRef.SetTable(grecBeanstreamLog);
            "Reference No." := grecNTNWebOrderDetail."CC Transaction ID";
            Insert;
        end;
        Commit;
    end;

    local procedure UpdateNTNBillPaymentHeader()
    begin
        NTNBillPaymentHeader."QIX Pmt CC Authorization Code" := gPaymentAuthCode;
        NTNBillPaymentHeader."QIX Pmt CC Response Code" := StatusText;
        NTNBillPaymentHeader."QIX Pmt CC Response Message" := gtxtMessageText;
        NTNBillPaymentHeader."QIX Pmt CC Transaction ID" := gPaymentTransactionID;
        NTNBillPaymentHeader."QIX Payment DateTime" := gTxtTrnDateTime;
        NTNBillPaymentHeader."QIX Pmt CC Trans Reference No." := 'PaymentMethod:CC--TransType:' + gPaymentTransactionReferentNo;
        NTNBillPaymentHeader."QIX Card Charged" := TRUE; // Update this field so it will not be included next time.
        NTNBillPaymentHeader."QIX Last Processing DateTime" := CurrentDateTime;
        NTNBillPaymentHeader.Modify;

        gcdeCreditCardType := NTNBillPaymentHeader."Credit Card Type"; // "Web Credit Card Type";
        COMMIT; // To Save Information From Response
    end;

    local procedure UpdateWebOrderDetail()
    var
        TransactionDate: Date;
        TransactionTime: Time;
    begin
        //if not grecNTNWebOrderDetail.Get(SalesHeader."No.") then
        //    exit;
        //It must be response related fields
        grecNTNWebOrderDetail."QIX Pmt CC Authorization Code" := gPaymentAuthCode;
        grecNTNWebOrderDetail."QIX Pmt CC Response Code" := gPaymentTransactionApproved;
        grecNTNWebOrderDetail."QIX Pmt CC Response Message" := gtxtMessageText;
        grecNTNWebOrderDetail."QIX Pmt CC Transaction ID" := gPaymentTransactionID;
        grecNTNWebOrderDetail."QIX Pmt CC Trans Reference No." := 'PaymentMethod:CC--TransType:PAC';
        GetTransactionDateTime(gTxtTrnDateTime, TransactionDate, TransactionTime);
        grecNTNWebOrderDetail."QIX Payment DateTime" := FORMAT(CreateDateTime(TransactionDate, TransactionTime));
        grecNTNWebOrderDetail."QIX CC Payment Amount" := gdectrnAmount;
        grecNTNWebOrderDetail."QIX Card Charged" := TRUE;
        grecNTNWebOrderDetail."QIX Last Error Code" := '';
        grecNTNWebOrderDetail."QIX Last Error Text" := '';
        grecNTNWebOrderDetail."QIX Last Processing DateTime" := CurrentDateTime;
        grecNTNWebOrderDetail.Modify;

        IF NOT SalesOrderDoesNotExist then BEGIN
            SalesHeader."QIX Card Charged" := TRUE;
            SalesHeader."QIX Last Error Code" := '';
            SalesHeader."QIX Last Error Text" := '';
            SalesHeader.Modify();
        END;
        gcdeCreditCardType := grecNTNWebOrderDetail."Web Credit Card Type";
    end;

    procedure SetWebOrderDetailManual(var SalesHeader: Record "Sales Header")
    begin
        if NTNBillPaymentHeader."CC Transaction Reference No." = 'PaymentMethod:CC--TransType:PAC' then
            Error('Pre-authorized Payment has already been completed for NTN Bill Payment %1.', NTNBillPaymentHeader."No.");

        NTNBillPaymentHeader."CC Transaction Reference No." := 'PaymentMethod:CC--TransType:Manual';
        NTNBillPaymentHeader.Modify;

        Message('Pre-authorized Payment has been set to Manual for NTN Bill Payment %1.', NTNBillPaymentHeader."No.");
    end;

    local procedure CreateDeposit(): Boolean
    var
        LocalNTNBillPaymentHeader: Record "NTN Bill Payment Header";
        LocalNTNBillPaymentLine: Record "NTN Bill Payment Line";
        LocalCustLdgeEntry: Record "Cust. Ledger Entry";
        lrecGenJnlLine: Record "Gen. Journal Line";
        lrecGenJnlLine2: Record "Gen. Journal Line";
        GenJnlBatch: Record "Gen. Journal Batch";
        DepositPost: Codeunit "Deposit-Post";
        LcdeDepositEntryDocNo: Code[20];
        LintResult: Integer;
        NextLineNo: Integer;
        GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        FinancialManagementProc: Codeunit "QIX Custom Procedures";
        lbolResult: Boolean;
        LocalDecTrnAmount: Decimal;
        GLEntryNo: Integer;
    begin
        //create (indirectly) Cash Receipt Deposit Entry
        gDepositHeader.RESET;
        gDepositHeader.SETRANGE("Journal Template Name", gGLSetup."Deposit Journal Template Name");
        gDepositHeader.SETRANGE("Journal Batch Name", gGLSetup."Deposit Journal Batch Name");
        gDepositHeader.SETRANGE("QIX NTN Bill Payment", TRUE);
        gDepositHeader.SETRANGE("Posting Date", Today);
        IF NOT gDepositHeader.FindFirst() THEN begin
            gDepositHeader.INIT;
            IF gDepositHeader."No." = '' THEN BEGIN
                gGLSetup.TESTFIELD("Deposit Nos.");
                NoSeriesMgt.InitSeries(gGLSetup."Deposit Nos.", gGLSetup."Deposit Nos.", TODAY, gDepositHeader."No.", gDepositHeader."No. Series");
            END;
            IF gDepositHeader."Posting Date" = 0D THEN
                gDepositHeader.VALIDATE("Posting Date", WORKDATE);
            gDepositHeader."Posting Description" := STRSUBSTNO('Deposit %1 %2', gDepositHeader.FIELDNAME("No."), gDepositHeader."No.");

            gDepositHeader."Journal Template Name" := gGLSetup."Deposit Journal Template Name";
            gDepositHeader."Journal Batch Name" := gGLSetup."Deposit Journal Batch Name";
            gDepositHeader.Validate("Bank Account No.", gGLSetup."Deposit Bal. Account No.");
            gDepositHeader.Validate("Posting Date", Today);
            GenJnlBatch.GET(gDepositHeader."Journal Template Name", gDepositHeader."Journal Batch Name");
            gDepositHeader."Reason Code" := GenJnlBatch."Reason Code";
            gDepositHeader."QIX NTN Bill Payment" := TRUE;
            gDepositHeader.INSERT;
        end;
        lcdeDepositEntryDocNo := gcdeCreditCardType + FORMAT(gPaymentTransactionID);

        NTNBillPaymentHeader.Validate("QIX Deposit Entry", true);
        NTNBillPaymentHeader.Validate("QIX Deposit No.", gDepositHeader."No.");
        NTNBillPaymentHeader.Validate("QIX Deposit Amount", -gdectrnAmount); // QIX Deposit Entry Amount
        NTNBillPaymentHeader.Modify;

        LocalDecTrnAmount := ABS(gdectrnAmount);
        gDepositHeader.Validate("Total Deposit Amount", gDepositHeader."Total Deposit Amount" + LocalDecTrnAmount);
        gDepositHeader.Modify();
        Commit;

        if NTNBillPaymentHeader."QIX Deposit Entry" then begin
            if NTNBillPaymentHeader."QIX Deposit No." = '' then
                Error(CDText001);
            if NTNBillPaymentHeader."QIX Deposit Amount" = 0 then
                Error(CDText002);
            if NTNBillPaymentHeader."QIX Deposit Amount" > 0 then
                Error(CDText003);

            GenJnlLine.LockTable;
            GenJnlLine.SetRange("Journal Template Name", gDepositHeader."Journal Template Name");
            GenJnlLine.SetRange("Journal Batch Name", gDepositHeader."Journal Batch Name");
            if not GenJnlLine.FindLast() then
                NextLineNo := 10000
            else
                NextLineNo := GenJnlLine."Line No." + 10000;

            GenJnlLine.Init;
            GenJnlLine."Journal Template Name" := gDepositHeader."Journal Template Name";
            GenJnlLine."Journal Batch Name" := gDepositHeader."Journal Batch Name";
            GenJnlLine."Line No." := NextLineNo;
            GenJnlLine."Account Type" := GenJnlLine."Account Type"::Customer;
            GenJnlLine.Validate("Account No.", NTNBillPaymentHeader."Customer No.");
            GenJnlLine.Validate("Posting Date", gDepositHeader."Posting Date");
            GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
            GenJnlLine."QIX Deposit" := True;
            GenJnlLine."Document No." := lcdeDepositEntryDocNo;
            GenJnlLine.Description := CopyStr('Deposit from NTN Bill Pmt: ' + NTNBillPaymentHeader."No.", 1, MAXSTRLEN(GenJnlLine.Description));
            GenJnlLine."QIX Source Document No." := GenJnlLine."Document No.";
            GenJnlLine."Bal. Account Type" := gGLSetup."Deposit Bal. Account Type";
            GenJnlLine.Validate("Bal. Account No.", gGLSetup."Deposit Bal. Account No.");
            GenJnlLine.Validate(Amount, NTNBillPaymentHeader."QIX Deposit Amount");
            GenJnlLine."QIX NTN Bill Payment No." := NTNBillPaymentHeader."No.";
            GenJnlLine."Source Code" := gSourceSetup.Deposits;
            GenJnlLine."QIX From NTN Bill Payment" := true;
            GenJnlLine."Applies-to ID" := lcdeDepositEntryDocNo;
            GenJnlLine."External Document No." := gDepositHeader."No.";
            GenJnlLine.Insert;
            NTNBillPaymentHeader."QIX Deposit Jnl Line No." := NextLineNo;
            NTNBillPaymentHeader.Modify(true);
        end;

        LocalCustLdgeEntry.RESET;
        LocalCustLdgeEntry.SetCurrentKey("Customer No.", "Applies-to ID", Open, Positive, "Due Date");
        LocalCustLdgeEntry.SetRange("Customer No.", NTNBillPaymentHeader."Customer No.");
        LocalCustLdgeEntry.SetRange("Applies-to ID", lcdeDepositEntryDocNo);
        LocalCustLdgeEntry.SetRange("Document Type", LocalCustLdgeEntry."Document Type"::Invoice);
        LocalCustLdgeEntry.SetRange(Open, true);
        LocalCustLdgeEntry.ModifyAll("Applies-to ID", '');

        LocalNTNBillPaymentLine.RESET;
        LocalNTNBillPaymentLine.SETRANGE("Document No.", NTNBillPaymentHeader."No.");
        IF LocalNTNBillPaymentLine.FindFirst() THEN begin
            repeat
                LocalCustLdgeEntry.RESET;
                LocalCustLdgeEntry.SetCurrentKey("Document No.", "Document Type", "Customer No.");
                LocalCustLdgeEntry.SetRange("Document No.", LocalNTNBillPaymentLine."Invoice No.");
                LocalCustLdgeEntry.SetRange("Document Type", LocalCustLdgeEntry."Document Type"::Invoice);
                LocalCustLdgeEntry.SetRange("Customer No.", NTNBillPaymentHeader."Customer No.");
                LocalCustLdgeEntry.SetRange(Open, true);
                IF LocalCustLdgeEntry.FindFirst() THEN begin
                    repeat
                        LocalCustLdgeEntry."Applies-to ID" := lcdeDepositEntryDocNo;
                        IF LocalNTNBillPaymentLine."Payment Amount" < LocalDecTrnAmount then begin
                            LocalCustLdgeEntry."Amount to Apply" := LocalNTNBillPaymentLine."Payment Amount";
                            LocalDecTrnAmount := LocalDecTrnAmount - LocalNTNBillPaymentLine."Payment Amount";
                        end else begin
                            LocalCustLdgeEntry."Amount to Apply" := LocalDecTrnAmount;
                            LocalDecTrnAmount := 0;
                        end;
                        LocalCustLdgeEntry.Modify();
                    until LocalCustLdgeEntry.Next() = 0;
                end;
            UNTIL (LocalNTNBillPaymentLine.Next() = 0) OR (LocalDecTrnAmount = 0);
        end;

        NTNBillPaymentHeader.Get(NTNBillPaymentHeader."No.");

        lintResult := 0;
        lbolResult := false;
        ClearLastError;
        Clear(gtxtLastErrorText);
        Clear(gtxtLastErrorCode);
        Commit;

        IF LastRecord then  // Post Deposit
            DepositPost.RUN(gDepositHeader);

        exit(true);
    end;

    local procedure GetTransactionDateTime(gTxtTrnDateTimeIn: Text[30]; var OutputDate: Date; var OutputTime: Time)
    var
        LocalTrnDateTime: DateTime;
        Year: Integer;
        Month: Integer;
        Day: Integer;
    begin
        IF NOT Evaluate(LocalTrnDateTime, gTxtTrnDateTimeIn) then begin
            Evaluate(Year, CopyStr(gTxtTrnDateTimeIn, 1, 4));
            gTxtTrnDateTimeIn := CopyStr(gTxtTrnDateTimeIn, 6);

            Evaluate(Month, CopyStr(gTxtTrnDateTimeIn, 1, 2));
            gTxtTrnDateTimeIn := CopyStr(gTxtTrnDateTimeIn, 4);

            Evaluate(Day, CopyStr(gTxtTrnDateTimeIn, 9, 2));
            gTxtTrnDateTimeIn := CopyStr(gTxtTrnDateTimeIn, 4);

            OutputDate := DMY2Date(Day, Month, Year);
            Evaluate(OutputTime, gTxtTrnDateTimeIn);
        END ELSE begin
            OutputDate := DT2Date(LocalTrnDateTime);
            OutputTime := DT2Time(LocalTrnDateTime);
        end;
    end;

    var
        NTNBillPaymentHeader: Record "NTN Bill Payment Header";
        grecNTNCreditCardProvider: Record "NTN Credit Card Provider";
        grecBeanstreamLog: Record "QIX Beanstream Transaction Log";
        grecNTNWebOrderDetail: Record "NTN Web Order Detail";
        GenJnlLine: Record "Gen. Journal Line";
        gDepositHeader: Record "Deposit Header";
        gGLSetup: Record "General Ledger Setup";
        gSourceSetup: Record "Source Code Setup";
        grecDepositSetup: Record "QIX Deposit Setup";
        PaymentChargeType: Enum "QIX NTN Bill Payment Charge";
        SalesHeader: Record "Sales Header";
        ShowErrorsEnabled: Boolean;
        TraceLogEnabled: Boolean;
        LastRecord: Boolean;
        WebOrderDoesNotExist: Boolean;
        SalesOrderDoesNotExist: Boolean;
        gPaymentTransactionID: Text[50];
        gPaymentTransactionApproved: Text[10];
        gcdeCreditCardType: Code[20];
        gdteTrnDate: Date;
        gdtTrnDateTime: DateTime;
        gdectrnAmount: Decimal;
        NextEntryNo: Integer;
        MissingWebServiceURLErr: Label 'The Bambora connection URL is not specified in the Credit Card Provider window.';
        MissingWebServicePVCErr: Label 'The Bambora PVC Operation is not configured in the Credit Card Provider window.';
        MissingPassCodeErr: Label 'The Bambora Passocde is not configured in the Credit Card Provider window.';
        CDText001: Label 'Deposits must have a document number.';
        CDText002: Label 'Deposits must have a dollar value.';
        CDText003: Label 'Deposit amounts must be negative.';
        gtxtMessageId: text[10];
        gtxtMessageText: Text;
        gPaymentTransactionReferentNo: Text[50];
        gtxtTrnId: Text;
        gPaymentAuthCode: Text;
        gtxtTrnAmount: Text;
        gtxtTrnDate: Text;
        gtxtErrorType: Text;
        gtxtErrorFields: Text;
        gtxtLastErrorText: Text[1024];
        gtxtLastErrorCode: Text[1024];
        gTxtTrnDateTime: Text[30];
        RequestURL: Text[250];
        StatusText: Text[50];
}