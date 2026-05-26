report 50087 "QIX Sales Order Charge Card"
{
    //ApplicationArea = All;
    Caption = 'Batch Sales Order Charge Card';
    ProcessingOnly = true;
    //UsageCategory = Tasks;

    dataset
    {
        dataitem("NTN Web Order Detail"; "NTN Web Order Detail")
        {
            RequestFilterFields = "No.", "Web Order No.", "Web Customer No.", "CC Transaction ID", "Credit Card Pre-Auth Date";
            trigger OnPreDataItem()
            begin
                "NTN Web Order Detail".FilterGroup(2);
                "NTN Web Order Detail".SetRange("QIX Card Charged", false);
                "NTN Web Order Detail".FilterGroup(0);
                CurrReport.Break(); // To Take User's Input
            end;

            trigger OnPostDataItem()
            var
                QIXSalesOrderChargeCardMgt: Codeunit "QIX NTN Bill Pmt Card Mgt";
            begin
                SalesOrderPaymentChargeType := SalesOrderPaymentChargeType::"Charge Sales Order";

                CLEAR(QIXSalesOrderChargeCardMgt);
                QIXSalesOrderChargeCardMgt.SetNTNWebOrderDetailExecutionParameters("NTN Web Order Detail", SalesOrderPaymentChargeType, ShowErrorsEnabled, TraceLogEnabled);
                QIXSalesOrderChargeCardMgt.Run();
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            //FromDate := CalcDate('-1D', Today);
            ToDate := CalcDate('-1D', Today);
            "NTN Web Order Detail".SETRANGE("Credit Card Pre-Auth Date", ToDate);
        end;
    }

    procedure SetShowErrors(ShowErrors: Boolean)
    begin
        ShowErrorsEnabled := ShowErrors;
    end;

    procedure SetCustomFilters(var NTNWebOrderDetailIn: Record "NTN Web Order Detail")
    begin
        "NTN Web Order Detail".CopyFilters(NTNWebOrderDetailIn);
    end;

    procedure SetTraceLog(TraceLog: Boolean)
    begin
        TraceLogEnabled := TraceLog;
    end;

    var
        ShowErrorsEnabled: Boolean;
        TraceLogEnabled: Boolean;
        FromDate: Date;
        ToDate: Date;
        SalesOrderPaymentChargeType: Enum "QIX NTN Bill Payment Charge";
}