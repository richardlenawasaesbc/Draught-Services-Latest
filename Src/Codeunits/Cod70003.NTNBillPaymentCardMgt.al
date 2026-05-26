codeunit 70003 "QIX NTN Bill Pmt Card Mgt"
{
    // 20240822 WO0557008-UC-007897 New Codeunit for processing Bambora NTN Bill Payment Card Pre-Authorized CC Payment Completion

    trigger OnRun()
    Begin
        Case PaymentChargeType OF
            PaymentChargeType::"Charge Card":
                Begin
                    ChargeNTNBillPaymentCard();
                End;
            PaymentChargeType::"Charge Sales Order":
                begin
                    ChargeWebSalesOrderChargeCard();
                end;
        End;
    End;

    procedure SetExecutionParameters(var NTNBillPaymentHeaderIn: Record "NTN Bill Payment Header"; NTNBillPaymentChargeTypeIn: Enum "QIX NTN Bill Payment Charge"; ShowErrorsEnabledIn: Boolean; TraceLogEnabledIn: Boolean)
    begin
        NTNBillPaymentHeader.CopyFilters(NTNBillPaymentHeaderIn);
        PaymentChargeType := NTNBillPaymentChargeTypeIn;
        ShowErrorsEnabled := ShowErrorsEnabledIn;
        TraceLogEnabled := TraceLogEnabledIn;
    end;

    procedure SetNTNWebOrderDetailExecutionParameters(var NTNWebOrderDetailIn: Record "NTN Web Order Detail"; SalesOrderPaymentChargeTypeIn: Enum "QIX NTN Bill Payment Charge"; ShowErrorsEnabledIn: Boolean; TraceLogEnabledIn: Boolean)
    begin
        NTNWebOrderDetail.CopyFilters(NTNWebOrderDetailIn);
        PaymentChargeType := SalesOrderPaymentChargeTypeIn;
        ShowErrorsEnabled := ShowErrorsEnabledIn;
        TraceLogEnabled := TraceLogEnabledIn;
    end;

    procedure SetSalesOrderExecutionParameters(var SalesHeaderIn: Record "Sales Header"; SalesOrderPaymentChargeTypeIn: Enum "QIX NTN Bill Payment Charge"; ShowErrorsEnabledIn: Boolean; TraceLogEnabledIn: Boolean)
    begin
        SalesHeader := SalesHeaderIn;
        PaymentChargeType := SalesOrderPaymentChargeTypeIn;
        ShowErrorsEnabled := ShowErrorsEnabledIn;
        TraceLogEnabled := TraceLogEnabledIn;
    end;

    local procedure ChargeNTNBillPaymentCard()
    var
        LocalNTNBillPaymentHeader: Record "NTN Bill Payment Header";
        //LocalNTNBillPmtCardProcess: Codeunit "QIX NTN Bill Pmt Card Process";
        LocalNTNBillPmtCardProcessJSON: Codeunit "QIX NTNBillPmtCard Prcess JSON";
        LastErrorText: Text;
        Position: Integer;
        OnLineNo: Integer;
        LastRecord: Boolean;
        CheckTimeText: Text[2];
        CheckTime: Integer;
    begin
        OpenWindow(Text000);
        InitializeVariables();

        TotalCount := NTNBillPaymentHeader.Count;

        IF NTNBillPaymentHeader.FindFirst() THEN begin
            repeat
                OnLineNo += 1;
                ClearLastError();

                UpdateWindow(1, NTNBillPaymentHeader."No.");
                UpdateRecord := FALSE;

                LocalNTNBillPaymentHeader := NTNBillPaymentHeader;
                LocalNTNBillPaymentHeader.TestField("QIX Card Charged", FALSE);

                IF (LocalNTNBillPaymentHeader."QIX Last Error Code" <> '') OR
                  (LocalNTNBillPaymentHeader."QIX Last Error Text" <> '')
                THEN BEGIN
                    LocalNTNBillPaymentHeader."QIX Last Error Code" := '';
                    LocalNTNBillPaymentHeader."QIX Last Error Text" := '';
                END;

                LastRecord := false;
                IF TotalCount = OnLineNo then
                    LastRecord := TRUE;

                CLEAR(LocalNTNBillPmtCardProcessJSON);
                LocalNTNBillPmtCardProcessJSON.SetExecutionParameters(LocalNTNBillPaymentHeader, PaymentChargeType, ShowErrorsEnabled, TraceLogEnabled, LastRecord);
                IF NOT LocalNTNBillPmtCardProcessJSON.Run() THEN begin
                    LocalNTNBillPaymentHeader.get(NTNBillPaymentHeader."No.");
                    LastErrorText := GetLastErrorText();
                    Position := StrPos(LastErrorText, ':');
                    if Position <> 0 then begin
                        CheckTimeText := CopyStr(LastErrorText, Position + 1, 2);
                        IF NOT Evaluate(CheckTime, CheckTimeText) THEN BEGIN // Evaluate means it is time.
                            LastErrorText := CopyStr(LastErrorText, Position + 1);
                            LastErrorText := DelChr(LastErrorText, '<>');
                        END;
                    end;
                    LocalNTNBillPaymentHeader."QIX Last Error Code" := CopyStr(GetLastErrorCode(), 1, MAXSTRLEN(LocalNTNBillPaymentHeader."QIX Last Error Code"));
                    LocalNTNBillPaymentHeader."QIX Last Error Text" := CopyStr(LastErrorText, 1, MAXSTRLEN(LocalNTNBillPaymentHeader."QIX Last Error Text"));
                    LocalNTNBillPaymentHeader."QIX Last Processing DateTime" := CurrentDateTime;
                    UpdateRecord := TRUE;
                    ErrorCount += 1;
                end;

                IF UpdateRecord THEN
                    LocalNTNBillPaymentHeader.Modify();
                Commit();
            UNTIL NTNBillPaymentHeader.Next() = 0;
        END;
        CloseWindow();

        IF Not ShowErrorsEnabled then
            ShowProcessResult(ObjectTypetoRun::Report, REPORT::"QIX NTN Bill Payment Card");
    end;

    procedure ChargeSalesOrderChargeCard()
    begin
        if not NTNWebOrderDetail.Get(SalesHeader."No.") then
            Error('Sales %1, %2 is not a Web Order.', SalesHeader."Document Type", SalesHeader."No.");

        NTNWebOrderDetail.SetRecFilter();
        ChargeWebSalesOrderChargeCard();
        SalesHeader.GET(SalesHeader."Document Type", SalesHeader."No."); // Read Again to Get Updated Infomration.
    end;

    local procedure ChargeWebSalesOrderChargeCard()
    var
        LocalNTNWebOrderDetail: Record "NTN Web Order Detail";
        LocalSalesHeader: Record "Sales Header";
        LocalSalesOrderChargeCardProcessJSON: Codeunit "QIX NTNBillPmtCard Prcess JSON";
        LastRecord: Boolean;
        Position: Integer;
        OnLineNo: Integer;
        LastErrorText: Text;
    begin
        OpenWindow(Text002);
        InitializeVariables();

        TotalCount := NTNWebOrderDetail.Count;

        IF NTNWebOrderDetail.FindFirst() THEN begin
            repeat
                OnLineNo += 1;
                ClearLastError();

                UpdateWindow(1, SalesHeader."No.");
                UpdateRecord := FALSE;

                LocalNTNWebOrderDetail := NTNWebOrderDetail;
                LocalNTNWebOrderDetail.TestField("QIX Card Charged", FALSE);

                IF (LocalNTNWebOrderDetail."QIX Last Error Code" <> '') OR
                  (LocalNTNWebOrderDetail."QIX Last Error Text" <> '')
                THEN BEGIN
                    LocalNTNWebOrderDetail."QIX Last Error Code" := '';
                    LocalNTNWebOrderDetail."QIX Last Error Text" := '';
                END;

                LastRecord := false;
                IF TotalCount = OnLineNo then
                    LastRecord := TRUE;

                CLEAR(LocalSalesOrderChargeCardProcessJSON);
                LocalSalesOrderChargeCardProcessJSON.SetNTNWebOrderDetailExecutionParameters(LocalNTNWebOrderDetail, PaymentChargeType, ShowErrorsEnabled, TraceLogEnabled, LastRecord);
                IF NOT LocalSalesOrderChargeCardProcessJSON.Run() THEN begin
                    LocalNTNWebOrderDetail.Get(LocalNTNWebOrderDetail."No.");
                    LastErrorText := GetLastErrorText();
                    Position := StrPos(LastErrorText, ':');
                    if Position <> 0 then begin
                        LastErrorText := CopyStr(LastErrorText, Position + 1);
                        LastErrorText := DelChr(LastErrorText, '<>');
                    end;
                    LocalNTNWebOrderDetail."QIX Last Error Code" := CopyStr(GetLastErrorCode(), 1, MAXSTRLEN(LocalNTNWebOrderDetail."QIX Last Error Code"));
                    LocalNTNWebOrderDetail."QIX Last Error Text" := CopyStr(LastErrorText, 1, MAXSTRLEN(LocalNTNWebOrderDetail."QIX Last Error Text"));
                    LocalNTNWebOrderDetail."QIX Last Processing DateTime" := CurrentDateTime;

                    IF LocalSalesHeader.GET(LocalSalesHeader."Document Type"::Order, LocalNTNWebOrderDetail."No.") THEN begin
                        LocalSalesHeader."QIX Last Error Code" := CopyStr(GetLastErrorCode(), 1, MAXSTRLEN(LocalSalesHeader."QIX Last Error Code"));
                        LocalSalesHeader."QIX Last Error Text" := CopyStr(LastErrorText, 1, MAXSTRLEN(LocalSalesHeader."QIX Last Error Text"));
                        LocalSalesHeader."QIX Last Processing DateTime" := CurrentDateTime;
                        LocalSalesHeader.Modify();
                    end;

                    UpdateRecord := TRUE;
                    ErrorCount += 1;
                end;

                IF UpdateRecord THEN
                    LocalNTNWebOrderDetail.Modify();
                Commit();
            UNTIL NTNWebOrderDetail.Next() = 0;
        END;
        CloseWindow();

        IF Not ShowErrorsEnabled then
            ShowProcessResult(ObjectTypetoRun::Report, REPORT::"QIX Sales Order Charge Card");
    end;

    local procedure OpenWindow(Message: Text[80])
    begin
        IF GuiAllowed then
            Window.Open(Message);
    end;

    local procedure UpdateWindow(UpdateNumber: Integer; UpdateValue: Text[80])
    begin
        IF GUIALLOWED THEN
            Window.UPDATE(UpdateNumber, UpdateValue);
    end;

    local procedure CloseWindow()
    begin
        IF GuiAllowed then
            Window.CLOSE;
    end;

    local procedure ShowProcessResult(ObjectTypetoRunIn: Option ,,,,Report,,Codeunit; ObjectIDToRunIn: Integer)
    var
        JobQueueLogEntry: Record "Job Queue Entry";
        TypeHelper: Codeunit "Type Helper";
    begin
        ResultMessage := STRSUBSTNO(Text001, TotalCount, (TotalCount - ErrorCount), ErrorCount);
        IF GUIALLOWED THEN
            MESSAGE(ResultMessage);
        //ELSE
        //    STARSingelInstance.SetJobQueueResultMessage(ResultMessage);
    end;

    local procedure InitializeVariables()
    begin
        TotalCount := 0;
        SuccessfulCount := 0;
        ErrorCount := 0;
        ResultMessage := '';
    end;

    [EventSubscriber(ObjectType::Page, Page::"NTN Bill Payment Card", 'OnOpenPageEvent', '', false, false)]
    local procedure Page23001888_NTNBillPaymentCard_OnOpenPageEvent(VAR Rec: Record "NTN Bill Payment Header")
    begin
        Rec.FilterGroup(2);
        Rec.SETRANGE("QIX Card Charged", false);
        Rec.FilterGroup(0);
    end;

    [EventSubscriber(ObjectType::Page, Page::"NTN Bill Payment List", 'OnOpenPageEvent', '', false, false)]
    local procedure Page23001889_NTNBillPaymentList_OnOpenPageEvent(VAR Rec: Record "NTN Bill Payment Header")
    begin
        Rec.FilterGroup(2);
        Rec.SETRANGE("QIX Card Charged", false);
        Rec.FilterGroup(0);
    end;

    var
        NTNBillPaymentHeader: Record "NTN Bill Payment Header";
        NTNWebOrderDetail: Record "NTN Web Order Detail";
        SalesHeader: Record "Sales Header";
        PaymentChargeType: Enum "QIX NTN Bill Payment Charge";
        ShowErrorsEnabled: Boolean;
        TraceLogEnabled: Boolean;
        UpdateRecord: Boolean;
        Window: Dialog;
        TotalCount: Integer;
        SuccessfulCount: Integer;
        ErrorCount: Integer;
        ObjectTypetoRun: Option ,,,,Report,,Codeunit;
        ResultMessage: Text[80];
        Text000: TextConst ENU = 'Processing NTN Bill Payment Card #1##########';
        Text001: TextConst ENU = 'Total Records: %1  Successful: %2  Errors: %3';
        Text002: TextConst ENU = 'Processing Sales Order #1##########';
}