report 50021 "QIX Aged Accounts Receiv. DS1"
{
    // AXVB00051 -
    //   20050503 - the source property of the control with ID = 60 (in Total Body 2 section) has been changed from
    //              "Cust. Ledger Entry".Description
    //              to FORMAT("Cust. Ledger Entry"."Document Type") + ' ' + "Cust. Ledger Entry"."Document No."
    // 
    // QIX01.01.01 23/05/2015 1CF_MBE Upgrade to NAV2015
    //                              Code added
    //                               Totals - OnPreDataItem()
    //                               Totals - OnAfterGetRecord()
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/AgedAccountsReceivDS1.rdlc';

    Caption = 'Aged Accounts Receivable DS1';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;
    dataset
    {
        dataitem(Customer; Customer)
        {
            PrintOnlyIfDetail = true;
            RequestFilterFields = "No.", "Customer Posting Group", "Payment Terms Code", "Salesperson Code";
            column(Customer_ID; Customer_ID)
            {
            }
            column(Customer_ID2; 'DI')
            {
            }
            column(TIME; Format(Time, 0, '<Hours12>:<Minutes,2> <AM/PM>'))
            {
            }
            column(SubTitle; SubTitle)
            {
            }
            column(CompanyInformation_Picture; CompanyInformation.Picture)
            {
            }
            column(DateTitle; DateTitle)
            {
            }
            column(Customer_TABLECAPTION__________FilterString; Customer.TableCaption + ': ' + FilterString)
            {
            }
            column(ColumnHeadHead; ColumnHeadHead)
            {
            }
            column(ColumnHead_1_; ColumnHead[1])
            {
            }
            column(ColumnHead_2_; ColumnHead[2])
            {
            }
            column(ColumnHead_3_; ColumnHead[3])
            {
            }
            column(ColumnHead_4_; ColumnHead[4])
            {
            }
            column(ShortDateTitle; ShortDateTitle)
            {
            }
            column(Customer__Search_Name_; "Search Name")
            {
            }
            column(Customer_Name; Name)
            {
                IncludeCaption = true;
            }
            column(Customer__Phone_No__; "Phone No.")
            {
                IncludeCaption = true;
            }
            column(Customer_Contact; Contact)
            {
                IncludeCaption = true;
            }
            column(CurrencyCodeToPrint; CurrencyCodeToPrint)
            {
            }
            column(BlockedDescription; BlockedDescription)
            {
            }
            column(OverLimitDescription; OverLimitDescription)
            {
            }
            column(Customer__Salesperson_Code_; "Salesperson Code")
            {
            }
            column(TotalBalanceDue__; "TotalBalanceDue$")
            {
            }
            column(BalanceDue___1_; "BalanceDue$"[1])
            {
            }
            column(BalanceDue___2_; "BalanceDue$"[2])
            {
            }
            column(BalanceDue___3_; "BalanceDue$"[3])
            {
            }
            column(BalanceDue___4_; "BalanceDue$"[4])
            {
            }
            column(PercentString_1_; PercentString[1])
            {
            }
            column(PercentString_2_; PercentString[2])
            {
            }
            column(PercentString_3_; PercentString[3])
            {
            }
            column(PercentString_4_; PercentString[4])
            {
            }
            column(PrintDetail; PrintDetail)
            {
            }
            column(PrintAmountsInLocal; PrintAmountsInLocal)
            {
            }
            column(FilterString; FilterString)
            {
            }
            column(GrandTotalBalanceDue_; GrandTotalBalanceDue)
            {
            }
            column(GrandBalanceDue_1_; GrandBalanceDue[1])
            {
            }
            column(GrandBalanceDue_2_; GrandBalanceDue[2])
            {
            }
            column(GrandBalanceDue_3_; GrandBalanceDue[3])
            {
            }
            column(GrandBalanceDue_4_; GrandBalanceDue[4])
            {
            }
            dataitem("Cust. Ledger Entry"; "Cust. Ledger Entry")
            {
                DataItemLink = "Customer No." = FIELD("No."), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter"), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter");
                DataItemTableView = SORTING("Customer No.", Open, Positive, "Due Date") WHERE(Open = CONST(true));

                trigger OnAfterGetRecord()
                begin
                    // Insert into table sorted by the appropriate date.
                    CalcFields("Remaining Amount");
                    case AgingMethod of
                        AgingMethod::"Due Date":
                            UpdateOpenLedgEntry("Entry No.", "Due Date", "Remaining Amount");
                        AgingMethod::"Trans Date":
                            UpdateOpenLedgEntry("Entry No.", "Posting Date", "Remaining Amount");
                        AgingMethod::"Document Date":
                            UpdateOpenLedgEntry("Entry No.", "Document Date", "Remaining Amount");
                    end;
                    CurrReport.Skip;    //  this fools the system into thinking that no details "printed"...yet
                end;

                trigger OnPreDataItem()
                begin
                    // Find ledger entries which are open and posted before the date of
                    // the aging.
                    LedgEntryLast := 0;
                    SetRange("Posting Date", 0D, PeriodEndingDate[1]);
                end;
            }
            dataitem(AfterAgeDateEntry; "Cust. Ledger Entry")
            {
                DataItemLink = "Customer No." = FIELD("No."), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter"), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter");
                DataItemTableView = SORTING("Customer No.", "Posting Date");
                PrintOnlyIfDetail = true;
                column(AfterAgeDateEntry_ID; AfterAgeDateEntry_ID)
                {
                }
                dataitem(ClosesAfterAgeDateEntry; "Cust. Ledger Entry")
                {
                    DataItemLink = "Entry No." = FIELD("Closed by Entry No.");
                    DataItemTableView = SORTING("Entry No.");

                    trigger OnAfterGetRecord()
                    begin
                        if AfterAgeDateEntry."Currency Code" = "Currency Code" then
                            ClosingAmount := AfterAgeDateEntry."Closed by Amount"
                        else
                            ClosingAmount :=
                              CurrExchRate.ExchangeAmtFCYToFCY(
                                AfterAgeDateEntry."Posting Date",
                                AfterAgeDateEntry."Currency Code",
                                "Currency Code",
                                AfterAgeDateEntry."Closed by Amount");
                        case AgingMethod of
                            AgingMethod::"Due Date":
                                UpdateOpenLedgEntry("Entry No.", "Due Date", -ClosingAmount);
                            AgingMethod::"Trans Date":
                                UpdateOpenLedgEntry("Entry No.", "Posting Date", -ClosingAmount);
                            AgingMethod::"Document Date":
                                UpdateOpenLedgEntry("Entry No.", "Document Date", -ClosingAmount);
                        end;
                        CurrReport.Skip;    //  this fools the system into thinking that no details "printed"...yet
                    end;

                    trigger OnPreDataItem()
                    begin
                        // Look for pre-aging-date entry which closed this
                        // after-aging-date entry, if the latter entry is closed.
                        if AfterAgeDateEntry."Closed by Amount" = 0 then
                            CurrReport.Break; // Optimization!
                        SetRange("Posting Date", 0D, PeriodEndingDate[1]);
                    end;
                }
                dataitem(ClosedByAfterAgeDateEntry; "Cust. Ledger Entry")
                {
                    DataItemLink = "Closed by Entry No." = FIELD("Entry No.");
                    DataItemTableView = SORTING("Closed by Entry No.");

                    trigger OnAfterGetRecord()
                    begin
                        case AgingMethod of
                            AgingMethod::"Due Date":
                                UpdateOpenLedgEntry("Entry No.", "Due Date", "Closed by Amount");
                            AgingMethod::"Trans Date":
                                UpdateOpenLedgEntry("Entry No.", "Posting Date", "Closed by Amount");
                            AgingMethod::"Document Date":
                                UpdateOpenLedgEntry("Entry No.", "Document Date", "Closed by Amount");
                        end;
                        CurrReport.Skip; //  this fools the system into thinking that no details "printed"...yet
                    end;

                    trigger OnPreDataItem()
                    begin
                        // Look for pre-aging-date entries which were closed by this
                        // after-aging-date entry, unless the latter entry closed nothing.
                        if (AfterAgeDateEntry.Amount
                            - AfterAgeDateEntry."Remaining Amount"
                            - AfterAgeDateEntry."Closed by Amount") = 0
                        then
                            CurrReport.Break; // Optimization!
                        SetRange("Posting Date", 0D, PeriodEndingDate[1]);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    AfterAgeDateEntry_ID += 1;
                    CalcFields(Amount, "Remaining Amount");
                end;

                trigger OnPreDataItem()
                begin
                    Clear(AfterAgeDateEntry_ID);
                    // Find ledger entries which are posted after the aging date and eliminate
                    // their application to ledger entries posted before the aging date.
                    SetFilter("Posting Date", '%1..', PeriodEndingDate[1] + 1);
                end;
            }
            dataitem(Totals; "Integer")
            {
                DataItemTableView = SORTING(Number);
                column(Totals_ID; Totals_ID)
                {
                }
                column(Totals_ID2; 'DI')
                {
                }
                column(AmountDueToPrint; AmountDueToPrint)
                {
                }
                column(AmountDue_1_; AmountDue[1])
                {
                }
                column(AmountDue_2_; AmountDue[2])
                {
                }
                column(AmountDue_3_; AmountDue[3])
                {
                }
                column(AmountDue_4_; AmountDue[4])
                {
                }
                column(AgingDate; Format(AgingDate))
                {
                }
                column(FORMAT__Cust__Ledger_Entry___Document_Type____________Cust__Ledger_Entry___Document_No__; Format("Cust. Ledger Entry"."Document Type") + ' ' + "Cust. Ledger Entry"."Document No.")
                {
                }
                column(Cust__Ledger_Entry___Document_Type_; "Cust. Ledger Entry"."Document Type")
                {
                }
                column(Cust__Ledger_Entry___External_Document_No__; "Cust. Ledger Entry"."External Document No.")
                {
                }
                column(Cust__Ledger_Entry___Currency_Code_; "Cust. Ledger Entry"."Currency Code")
                {
                }
                column(Cust__Ledger_Entry___Salesperson_Code_; "Cust. Ledger Entry"."Salesperson Code")
                {
                }
                column(CreditLimitToPrint; CreditLimitToPrint)
                {
                }
                column(PercentString_1__Control4; PercentString[1])
                {
                }
                column(PercentString_2__Control5; PercentString[2])
                {
                }
                column(PercentString_3__Control6; PercentString[3])
                {
                }
                column(PercentString_4__Control7; PercentString[4])
                {
                }
                column(Customer__No__; Customer."No.")
                {
                }
                column(CurrencyCodeToPrint_Control104; CurrencyCodeToPrint)
                {
                }
                column(SubtotalPercentString1; SubtotalPercentString[1])
                {
                }
                column(SubtotalPercentString2; SubtotalPercentString[2])
                {
                }
                column(SubtotalPercentString3; SubtotalPercentString[3])
                {
                }
                column(SubtotalPercentString4; SubtotalPercentString[4])
                {
                }

                trigger OnAfterGetRecord()
                begin
                    Clear(AmountDue);
                    AmountDueToPrint := 0;
                    Totals_ID += 1;
                    "Cust. Ledger Entry".Get(LedgEntryNo[Number]);
                    if "Cust. Ledger Entry"."Currency Code" = '' then
                        "Cust. Ledger Entry"."Remaining Amt. (LCY)" := LedgEntryRemAmt[Number]
                    else
                        "Cust. Ledger Entry"."Remaining Amt. (LCY)" :=
                          Round(
                            CurrExchRate.ExchangeAmtFCYToFCY(
                              PeriodEndingDate[1],
                              "Cust. Ledger Entry"."Currency Code",
                              '',
                              LedgEntryRemAmt[Number]));
                    if PrintAmountsInLocal then begin
                        "Cust. Ledger Entry"."Remaining Amount" :=
                          Round(
                            CurrExchRate.ExchangeAmtFCYToFCY(
                              PeriodEndingDate[1],
                              "Cust. Ledger Entry"."Currency Code",
                              Customer."Currency Code",
                              LedgEntryRemAmt[Number]),
                            Currency."Amount Rounding Precision");
                        AmountDueToPrint := "Cust. Ledger Entry"."Remaining Amount";
                    end else
                        AmountDueToPrint := "Cust. Ledger Entry"."Remaining Amt. (LCY)";

                    case AgingMethod of
                        AgingMethod::"Due Date":
                            AgingDate := "Cust. Ledger Entry"."Due Date";
                        AgingMethod::"Trans Date":
                            AgingDate := "Cust. Ledger Entry"."Posting Date";
                        AgingMethod::"Document Date":
                            AgingDate := "Cust. Ledger Entry"."Document Date";
                    end;
                    j := 0;
                    while AgingDate <= PeriodEndingDate[j + 1] do
                        j := j + 1;
                    if j = 0 then
                        j := 1;

                    AmountDue[j] := AmountDueToPrint;
                    "BalanceDue$"[j] := "BalanceDue$"[j] + "Cust. Ledger Entry"."Remaining Amt. (LCY)";

                    CustTotAmountDue[j] := AmountDueToPrint;
                    CustTotAmountDueToPrint += AmountDueToPrint;

                    // Do NOT use the following fields in the sections:
                    //   "Applied-To Doc. Type"
                    //   "Applied-To Doc. No."
                    //   Open
                    //   "Paym. Disc. Taken"
                    //   "Closed by Entry No."
                    //   "Closed at Date"
                    //   "Closed by Amount"

                    CalcPercents(CustTotAmountDueToPrint, CustTotAmountDue, true);

                    "TotalBalanceDue$" := 0;
                    for j := 1 to 4 do
                        "TotalBalanceDue$" := "TotalBalanceDue$" + "BalanceDue$"[j];
                    CalcPercents("TotalBalanceDue$", "BalanceDue$", false);
                end;

                trigger OnPreDataItem()
                begin
                    Clear(Totals_ID);
                    Clear(AmountDue);
                    Clear(CustTotAmountDue);
                    Clear(CustTotAmountDueToPrint);
                    SetRange(Number, 1, LedgEntryLast);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Customer_ID += 1;
                if PrintAmountsInLocal then begin
                    CurrencyCodeToPrint := Text001 + ' ';
                    GetCurrencyRecord(Currency, "Currency Code");
                    CurrencyCodeToPrint := CurrencyCodeToPrint + Currency.Description;
                    CurrencyFactor := CurrExchRate.ExchangeRate(PeriodEndingDate[1], "Currency Code");
                end else
                    CurrencyCodeToPrint := '';

                if Blocked <> Blocked::" " then
                    BlockedDescription := StrSubstNo(Text002, Blocked)
                else
                    BlockedDescription := '';

                if "Credit Limit (LCY)" = 0 then begin
                    CreditLimitToPrint := Text003;
                    OverLimitDescription := '';
                end else begin
                    SetRange("Date Filter", 0D, PeriodEndingDate[1]);
                    CalcFields("Net Change (LCY)");
                    if "Net Change (LCY)" > "Credit Limit (LCY)" then
                        OverLimitDescription := Text004
                    else
                        OverLimitDescription := '';
                    if PrintAmountsInLocal and ("Currency Code" <> '') then
                        "Credit Limit (LCY)" :=
                          CurrExchRate.ExchangeAmtLCYToFCY(PeriodEndingDate[1], "Currency Code", "Credit Limit (LCY)", CurrencyFactor);
                    CreditLimitToPrint := Format(Round("Credit Limit (LCY)", 1));
                end;

                LedgEntryLast := 0;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Customer_ID);
                Clear("BalanceDue$");
                CompanyInformation.CalcFields(Picture);

                if PrintDetail then
                    SubTitle := Text006
                else
                    SubTitle := Text007;

                SubTitle := SubTitle + Text008 + ' ' + Format(PeriodEndingDate[1], 0, 4) + ')';

                if AgingMethod = AgingMethod::"Due Date" then begin
                    DateTitle := Text009;
                    ShortDateTitle := Text010;
                    ColumnHead[2] := Text011 + ' '
                                     + Format(PeriodEndingDate[1] - PeriodEndingDate[3])
                                     + Text012;
                    ColumnHeadHead := Text013 + ' ';
                end else
                    if AgingMethod = AgingMethod::"Trans Date" then begin
                        DateTitle := Text014;
                        ShortDateTitle := Text015;
                        ColumnHead[2] := Format(PeriodEndingDate[1] - PeriodEndingDate[2] + 1)
                                         + ' - '
                                         + Format(PeriodEndingDate[1] - PeriodEndingDate[3])
                                         + Text012;
                        ColumnHeadHead := Text016 + ' ';
                    end else begin
                        DateTitle := Text017;
                        ShortDateTitle := Text018;
                        ColumnHead[2] := Format(PeriodEndingDate[1] - PeriodEndingDate[2] + 1)
                                         + ' - '
                                         + Format(PeriodEndingDate[1] - PeriodEndingDate[3])
                                         + Text012;
                        ColumnHeadHead := Text016 + ' ';
                    end;

                ColumnHead[1] := Text019;
                ColumnHead[3] := Format(PeriodEndingDate[1] - PeriodEndingDate[3] + 1)
                                 + ' - '
                                 + Format(PeriodEndingDate[1] - PeriodEndingDate[4])
                                 + Text012;
                ColumnHead[4] := Text020 + ' '
                                 + Format(PeriodEndingDate[1] - PeriodEndingDate[4])
                                 + Text012;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field("PeriodEndingDate[1]"; PeriodEndingDate[1])
                    {
                        Caption = 'Aged as of';
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            PeriodEndingDate1OnAfterValida;
                        end;
                    }
                    field(AgingMethod; AgingMethod)
                    {
                        Caption = 'Aged by';
                        OptionCaption = 'Trans Date,Due Date,Document Date';
                        ApplicationArea = All;
                    }
                    field(PeriodCalculation; PeriodCalculation)
                    {
                        Caption = 'Length of Aging Periods';
                        DateFormula = true;
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            if PeriodCalculation = '' then
                                Error('You must enter a period calculation in the '
                                      + 'Length of Aging Periods field');
                        end;
                    }
                    field(PrintAmountsInLocal; PrintAmountsInLocal)
                    {
                        Caption = 'Print Amounts in Customer''s Currency';
                        MultiLine = true;
                        ApplicationArea = All;
                    }
                    field(PrintDetail; PrintDetail)
                    {
                        Caption = 'Print Detail';
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }

        trigger OnOpenPage()
        begin
            if PeriodEndingDate[1] = 0D then begin
                PeriodEndingDate[1] := WorkDate;
                PeriodCalculation := '30D';
            end;
        end;
    }

    labels
    {
        Aged_Accounts_ReceivableCaptionLbl = 'Aged Accounts Receivable';
        CurrReport_PAGENOCaptionLbl = 'Page';
        Aged_byCaptionLbl = 'Aged by';
        Amounts_are_in_the_customer_s_local_currency__report_totals_are_in_US_Dollars__CaptionLbl = 'Amounts are in the customer''''s local currency (report totals are in US Dollars).';
        Licensee__CaptionLbl = 'Licensee #';
        AmountDueToPrint_Control74CaptionLbl = 'Balance Due';
        Rep_________Credit_LimitCaptionLbl = 'Rep         Credit Limit';
        Licensee__Caption_Control22Lbl = 'Licensee #';
        NameCaptionLbl = 'Name';
        Cust__Ledger_Entry___External_Document_No__CaptionLbl = 'Number';
        FORMAT__Cust__Ledger_Entry___Document_Type____________Cust__Ledger_Entry___Document_No__CaptionLbl = 'Description';
        Cust__Ledger_Entry___Document_Type_CaptionLbl = 'Type';
        AmountDueToPrint_Control63CaptionLbl = 'Balance Due';
        Cust__Ledger_Entry___Currency_Code_CaptionLbl = 'Doc. Curr.';
        DocumentCaptionLbl = 'Document';
        Rep_CaptionLbl = 'Rep.';
        Report_Total_Amount_Due___CaptionLbl = 'Report Total Amount Due($)';
        Report_Total_Amount_Due___Caption_Control8Lbl = 'Report Total Amount Due($)';
        Balance_ForwardCaptionLbl = 'Balance Forward';
        Balance_to_Carry_ForwardCaptionLbl = 'Balance to Carry Forward';
        Total_Amount_DueCaptionLbl = 'Total Amount Due';
        Total_Amount_DueCaption_Control86Lbl = 'Total Amount Due';
        Credit_Limit_CaptionLbl = 'Credit Limit:';
    }

    trigger OnPreReport()
    begin
        if AgingMethod = AgingMethod::"Due Date" then begin
            PeriodEndingDate[2] := PeriodEndingDate[1];
            for j := 3 to 4 do
                PeriodEndingDate[j] := CalcDate('-(' + PeriodCalculation + ')', PeriodEndingDate[j - 1]);
        end else begin
            for j := 2 to 4 do
                PeriodEndingDate[j] := CalcDate('-(' + PeriodCalculation + ')', PeriodEndingDate[j - 1]);
        end;
        PeriodEndingDate[5] := 0D;
        CompanyInformation.Get('');
        GLSetup.Get;
        FilterString := Customer.GetFilters;
    end;

    var
        CompanyInformation: Record "Company Information";
        CustomerLedgerEntry2: Record "Cust. Ledger Entry";
        Currency: Record Currency;
        CurrExchRate: Record "Currency Exchange Rate";
        GLSetup: Record "General Ledger Setup";
        PeriodCalculation: Code[10];
        AgingMethod: Option "Trans Date","Due Date","Document Date";
        PrintAmountsInLocal: Boolean;
        PrintDetail: Boolean;
        AmountDue: array[4] of Decimal;
        "BalanceDue$": array[4] of Decimal;
        ClosingAmount: Decimal;
        ColumnHead: array[4] of Text[14];
        ColumnHeadHead: Text[59];
        PercentString: array[4] of Text[10];
        SubTotalPercentString: array[4] of Text[10];
        CustTotAmountDue: array[4] of Decimal;
        CustTotAmountDueToPrint: Decimal;
        Percent: Decimal;
        "TotalBalanceDue$": Decimal;
        AmountDueToPrint: Decimal;
        CreditLimitToPrint: Text[25];
        BlockedDescription: Text[60];
        OverLimitDescription: Text[18];
        j: Integer;
        CurrencyFactor: Decimal;
        CurrencyCodeToPrint: Text[50];
        FilterString: Text[250];
        SubTitle: Text[88];
        DateTitle: Text[20];
        ShortDateTitle: Text[8];
        PeriodEndingDate: array[5] of Date;
        AgingDate: Date;
        LedgEntryLast: Integer;
        LedgEntryNo: array[9999] of Integer;
        LedgEntryDate: array[9999] of Date;
        LedgEntryRemAmt: array[9999] of Decimal;
        Text000: Label 'US Dollars';
        Text001: Label 'Amounts are in';
        Text002: Label '*** This customer is blocked  for %1 processing ***  ';
        Text003: Label 'No Limit';
        Text004: Label '*** Over Limit ***';
        Text005: Label 'The report has a limit of %1 open ledger entries per customer.';
        Text006: Label '(Detail';
        Text007: Label '(Summary';
        Text008: Label ', aged as of';
        Text009: Label 'due date.';
        Text010: Label 'Due Date';
        Text011: Label 'Up To';
        Text012: Label ' Days';
        Text013: Label ' Aged Overdue Amounts';
        Text014: Label 'transaction date.';
        Text015: Label 'Trx Date';
        Text016: Label ' Aged Customer Balances';
        Text017: Label 'document date.';
        Text018: Label 'Doc Date';
        Text019: Label 'Current';
        Text020: Label 'Over';
        Customer_ID: Integer;
        AfterAgeDateEntry_ID: Integer;
        Totals_ID: Integer;
        PrevCustomerNo: Code[20];
        TotalNumberOfEntries: Integer;
        GrandTotalBalanceDue: Decimal;
        GrandBalanceDue: array[4] of Decimal;

    procedure UpdateOpenLedgEntry(No: Integer; Date: Date; Amount: Decimal)
    var
        i: Integer;
    begin
        i := 1;
        while (i <= LedgEntryLast) and (LedgEntryDate[i] < Date) do
            i := i + 1;
        while (i <= LedgEntryLast) and
              (LedgEntryDate[i] = Date) and (LedgEntryNo[i] < No)
        do
            i := i + 1;

        if (LedgEntryDate[i] = Date) and (LedgEntryNo[i] = No) then
            LedgEntryRemAmt[i] := LedgEntryRemAmt[i] + Amount
        else begin
            if LedgEntryLast = ArrayLen(LedgEntryNo) then
                Error(Text005, ArrayLen(LedgEntryNo));
            for j := LedgEntryLast downto i do begin
                LedgEntryNo[j + 1] := LedgEntryNo[j];
                LedgEntryDate[j + 1] := LedgEntryDate[j];
                LedgEntryRemAmt[j + 1] := LedgEntryRemAmt[j];
            end;
            LedgEntryNo[i] := No;
            LedgEntryDate[i] := Date;
            LedgEntryRemAmt[i] := Amount;
            LedgEntryLast := LedgEntryLast + 1;
        end;
    end;

    procedure CalcPercents(Total: Decimal; Amounts: array[4] of Decimal; Subtotal: Boolean)
    var
        i: Integer;
        j: Integer;
    begin
        Clear(PercentString);
        if Subtotal then
            Clear(SubTotalPercentString);
        if Total <> 0 then
            for i := 1 to 4 do begin
                Percent := Amounts[i] / Total * 100.0;
                if StrLen(Format(Round(Percent))) + 4 > MaxStrLen(PercentString[1]) then
                    PercentString[i] := PadStr(PercentString[i], MaxStrLen(PercentString[i]), '*')
                else begin
                    PercentString[i] := Format(Round(Percent));
                    j := StrPos(PercentString[i], '.');
                    if j = 0 then
                        PercentString[i] := PercentString[i] + '.00'
                    else
                        if j = StrLen(PercentString[i]) - 1 then
                            PercentString[i] := PercentString[i] + '0';
                    PercentString[i] := PercentString[i] + '%';
                end;
                if Subtotal then
                    SubTotalPercentString[i] := PercentString[i];
            end;
    end;

    local procedure GetCurrencyRecord(var Currency: Record Currency; CurrencyCode: Code[10])
    begin
        if CurrencyCode = '' then begin
            if GLSetup."LCY Code" <> '' then begin
                if Currency.Code <> GLSetup."LCY Code" then
                    if not Currency.Get(GLSetup."LCY Code") then
                        GLSetup."LCY Code" := '';
            end;
            if GLSetup."LCY Code" = '' then begin
                Clear(Currency);
                Currency.Description := Text000;
            end;
        end else
            if Currency.Code <> CurrencyCode then
                Currency.Get(CurrencyCode);
    end;

    local procedure PeriodEndingDate1OnAfterValida()
    begin
        if PeriodEndingDate[1] = 0D then
            PeriodEndingDate[1] := WorkDate;
    end;
}

