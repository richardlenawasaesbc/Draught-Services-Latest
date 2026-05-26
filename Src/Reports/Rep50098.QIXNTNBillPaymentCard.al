report 50098 "QIX NTN Bill Payment Card"
{
    //ApplicationArea = All;
    Caption = 'Batch NTN Bill Payment Card';
    ProcessingOnly = true;
    //UsageCategory = Tasks;

    dataset
    {
        dataitem(NTNBillPaymentHeader; "NTN Bill Payment Header")
        {
            RequestFilterFields = "No.", "Customer No.", "Web Transaction No.", "Credit Card Type";
            trigger OnPreDataItem()
            begin
                NTNBillPaymentHeader.FilterGroup(2);
                NTNBillPaymentHeader.SetRange("QIX Card Charged", false);
                NTNBillPaymentHeader.FilterGroup(0);
                CurrReport.Break(); // To Take User's Input
            end;

            trigger OnPostDataItem()
            var
                QIXNTNBillPmtCardMgt: Codeunit "QIX NTN Bill Pmt Card Mgt";
            begin
                NTNBillPaymentChargeType := NTNBillPaymentChargeType::"Charge Card";

                CLEAR(QIXNTNBillPmtCardMgt);
                QIXNTNBillPmtCardMgt.SetExecutionParameters(NTNBillPaymentHeader, NTNBillPaymentChargeType, ShowErrorsEnabled, TraceLogEnabled);
                QIXNTNBillPmtCardMgt.Run();
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            //FromDate := CalcDate('-1D', Today);
            ToDate := CalcDate('-1D', Today);
            //NTNBillPaymentHeader.SETRANGE("Payment Date", FromDate, ToDate);
            NTNBillPaymentHeader.SETRANGE("Payment Date", ToDate);
        end;
    }

    procedure SetShowErrors(ShowErrors: Boolean)
    begin
        ShowErrorsEnabled := ShowErrors;
    end;

    procedure SetCustomFilters(var NTNBillPaymentHeaderIn: Record "NTN Bill Payment Header")
    begin
        NTNBillPaymentHeader.CopyFilters(NTNBillPaymentHeaderIn);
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
        NTNBillPaymentChargeType: Enum "QIX NTN Bill Payment Charge";
}