report 50051 "QIX Customer Statement DS"
{
    // QIX01.01.01 28/05/15 1CF_MBE Upgrade to NAV2015
    // QIX01.01.09 20151210 CST - change the left margin from 0.35cm to 0.15cm
    // QIX01.01.13 20151230 CST - change the left margin from 0.55cm to 0.70cm
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/CustomerStatementDS.rdlc';

    Caption = 'Customer Statement DS';
    PreviewMode = PrintLayout;
    UsageCategory = Documents;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(PictureLoop; "Integer")
        {
            DataItemTableView = SORTING(Number) WHERE(Number = FILTER(1));
            column(CompanyInformation_Picture; CompanyInformation.Picture)
            {
            }
        }
        dataitem(Customer; Customer)
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Print Statements", "Date Filter";
            column(Customer_ID; Customer_ID)
            {
            }
            dataitem(HeaderFooter; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(HeaderFooter_ID; HeaderFooter_ID)
                {
                }
                column(HeaderFooter_ID2; 'DI')
                {
                }
                column(ToDate; Format(ToDate))
                {
                }
                column(Customer__No__; Customer."No.")
                {
                }
                column(CustomerAddress_1_; CustomerAddress[1])
                {
                }
                column(CustomerAddress_2_; CustomerAddress[2])
                {
                }
                column(CustomerAddress_3_; CustomerAddress[3])
                {
                }
                column(CustomerAddress_4_; CustomerAddress[4])
                {
                }
                column(CustomerAddress_5_; CustomerAddress[5])
                {
                }
                column(CustomerAddress_6_; CustomerAddress[6])
                {
                }
                column(CustomerAddress_7_; CustomerAddress[7])
                {
                }
                column(CustomerAddress_8_; CustomerAddress[8])
                {
                }
                column(CurrencyDesc; CurrencyDesc)
                {
                }
                column(DebitBalance; DebitBalance)
                {
                }
                column(CreditBalance; -CreditBalance)
                {
                }
                column(BalanceToPrint; BalanceToPrint)
                {
                }
                column(AgingDaysText; AgingDaysText)
                {
                }
                column(AgingHead_1_; AgingHead[1])
                {
                }
                column(AgingHead_2_; AgingHead[2])
                {
                }
                column(AgingHead_3_; AgingHead[3])
                {
                }
                column(AgingHead_4_; AgingHead[4])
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
                column(TempAmountDue_1_; TempAmountDue[1])
                {
                }
                column(TempAmountDue_3_; TempAmountDue[3])
                {
                }
                column(TempAmountDue_2_; TempAmountDue[2])
                {
                }
                column(TempAmountDue_4_; TempAmountDue[4])
                {
                }
                column(STATEMENTCaption; STATEMENTCaptionLbl)
                {
                }
                column(Statement_Date_Caption; Statement_Date_CaptionLbl)
                {
                }
                column(Account_Number_Caption; Account_Number_CaptionLbl)
                {
                }
                column(Page_Caption; Page_CaptionLbl)
                {
                }
                column(RETURN_THIS_PORTION_OF_STATEMENT_WITH_YOUR_PAYMENT_Caption; RETURN_THIS_PORTION_OF_STATEMENT_WITH_YOUR_PAYMENT_CaptionLbl)
                {
                }
                column(Amount_RemittedCaption; Amount_RemittedCaptionLbl)
                {
                }
                column(Cust__Ledger_Entry___Document_No__Caption; Cust__Ledger_Entry___Document_No__CaptionLbl)
                {
                }
                column(Cust__Ledger_Entry___Posting_Date_Caption; Cust__Ledger_Entry___Posting_Date_CaptionLbl)
                {
                }
                column(GetTermsString__Cust__Ledger_Entry__Caption; GetTermsString__Cust__Ledger_Entry__CaptionLbl)
                {
                }
                column(Cust__Ledger_Entry___Document_Type_Caption; Cust__Ledger_Entry___Document_Type_CaptionLbl)
                {
                }
                column(Cust__Ledger_Entry___Remaining_Amount_Caption; Cust__Ledger_Entry___Remaining_Amount_CaptionLbl)
                {
                }
                column(Cust__Ledger_Entry___Remaining_Amount__Control47Caption; Cust__Ledger_Entry___Remaining_Amount__Control47CaptionLbl)
                {
                }
                column(BalanceToPrint_Control48Caption; BalanceToPrint_Control48CaptionLbl)
                {
                }
                column(Email__draught_thebeerstore_caCaption; Email__draught_thebeerstore_caCaptionLbl)
                {
                }
                column(TOLL_FREE__1_800_668_4718Caption; TOLL_FREE__1_800_668_4718CaptionLbl)
                {
                }
                column(PHONE__905_829_9015__FAX__905_829_9054Caption; PHONE__905_829_9015__FAX__905_829_9054CaptionLbl)
                {
                }
                column(GST_REGISTRATION_NO__R120989330Caption; GST_REGISTRATION_NO__R120989330CaptionLbl)
                {
                }
                column(External_Doc_No_Caption; External_Doc_No_CaptionLbl)
                {
                }
                column(Statement_BalanceCaption; Statement_BalanceCaptionLbl)
                {
                }
                column(Statement_BalanceCaption_Control25; Statement_BalanceCaption_Control25Lbl)
                {
                }
                column(Statement_Aging_Caption; Statement_Aging_CaptionLbl)
                {
                }
                column(Aged_amounts_Caption; Aged_amounts_CaptionLbl)
                {
                }
                column(AgingMethod; Format(AgingMethod, 0, 2))
                {
                }
                column(printfooter3ornot; (AgingMethod <> AgingMethod::None) and StatementComplete)
                {
                }
                column(printfooter2ornot; (AgingMethod = AgingMethod::None) and StatementComplete)
                {
                }
                dataitem("Cust. Ledger Entry"; "Cust. Ledger Entry")
                {
                    DataItemLink = "Customer No." = FIELD("No."), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter");
                    DataItemLinkReference = Customer;
                    DataItemTableView = SORTING("Customer No.", Open) WHERE(Open = CONST(true));

                    trigger OnAfterGetRecord()
                    begin
                        // Insert into table sorted by the appropriate date.
                        CalcFields("Remaining Amount");
                        case AgingMethod of
                            AgingMethod::"Due Date":
                                UpdateOpenLedgEntry("Entry No.", "Due Date", "Remaining Amount");
                            AgingMethod::"Trans Date",
                          AgingMethod::None:
                                UpdateOpenLedgEntry("Entry No.", "Posting Date", "Remaining Amount");
                            AgingMethod::"Doc Date":
                                UpdateOpenLedgEntry("Entry No.", "Document Date", "Remaining Amount");
                        end;
                    end;

                    trigger OnPreDataItem()
                    begin
                        if (AgingMethod = AgingMethod::None) and (StatementStyle = StatementStyle::Balance) then
                            CurrReport.Break;    // Optimization

                        // Find ledger entries which are open and posted before the statement date.
                        LedgEntryLast := 0;
                        SetRange("Posting Date", 0D, ToDate);
                    end;
                }
                dataitem(AfterStmntDateEntry; "Cust. Ledger Entry")
                {
                    DataItemLink = "Customer No." = FIELD("No."), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter");
                    DataItemLinkReference = Customer;
                    DataItemTableView = SORTING("Customer No.", "Posting Date");
                    column(AfterStmntDateEntry_ID; AfterStmntDateEntry_ID)
                    {
                    }
                    dataitem(ClosesAfterStmntDateEntry; "Cust. Ledger Entry")
                    {
                        DataItemLink = "Entry No." = FIELD("Closed by Entry No.");
                        DataItemTableView = SORTING("Entry No.");

                        trigger OnAfterGetRecord()
                        begin
                            if AfterStmntDateEntry."Currency Code" = "Currency Code" then
                                ClosingAmount := AfterStmntDateEntry."Closed by Amount"
                            else
                                ClosingAmount :=
                                  CurrExchRate.ExchangeAmtFCYToFCY(
                                    AfterStmntDateEntry."Posting Date",
                                    AfterStmntDateEntry."Currency Code",
                                    "Currency Code",
                                    AfterStmntDateEntry."Closed by Amount");
                            case AgingMethod of
                                AgingMethod::"Due Date":
                                    UpdateOpenLedgEntry("Entry No.", "Due Date", -ClosingAmount);
                                AgingMethod::"Trans Date",
                              AgingMethod::None:
                                    UpdateOpenLedgEntry("Entry No.", "Posting Date", -ClosingAmount);
                                AgingMethod::"Doc Date":
                                    UpdateOpenLedgEntry("Entry No.", "Document Date", -ClosingAmount);
                            end;
                        end;

                        trigger OnPreDataItem()
                        begin
                            // Look for pre-statement-date entry which closed this
                            // post-statement-date entry, if the latter entry is closed.
                            if AfterStmntDateEntry."Closed by Amount" = 0 then
                                CurrReport.Break; // Optimization!
                            SetRange("Posting Date", 0D, ToDate);
                        end;
                    }
                    dataitem(ClosedByAfterStmntDateEntry; "Cust. Ledger Entry")
                    {
                        DataItemLink = "Closed by Entry No." = FIELD("Entry No.");
                        DataItemTableView = SORTING("Closed by Entry No.");

                        trigger OnAfterGetRecord()
                        begin
                            case AgingMethod of
                                AgingMethod::"Due Date":
                                    UpdateOpenLedgEntry("Entry No.", "Due Date", "Closed by Amount");
                                AgingMethod::"Trans Date",
                              AgingMethod::None:
                                    UpdateOpenLedgEntry("Entry No.", "Posting Date", "Closed by Amount");
                                AgingMethod::"Doc Date":
                                    UpdateOpenLedgEntry("Entry No.", "Document Date", "Closed by Amount");
                            end;
                        end;

                        trigger OnPreDataItem()
                        begin
                            // Look for pre-statement-date entries which were closed by this
                            // post-statement-date entry, unless the latter entry closed nothing.
                            if (AfterStmntDateEntry.Amount
                                - AfterStmntDateEntry."Remaining Amount"
                                - AfterStmntDateEntry."Closed by Amount") = 0
                            then
                                CurrReport.Break; // Optimization!
                            SetRange("Posting Date", 0D, ToDate);
                        end;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        AfterStmntDateEntry_ID += 1;
                        CalcFields(Amount, "Remaining Amount");
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(AfterStmntDateEntry_ID);
                        if (AgingMethod = AgingMethod::None) and (StatementStyle = StatementStyle::Balance) then
                            CurrReport.Break;    // Optimization

                        // Find ledger entries which are posted after the statement date and eliminate
                        // their application to ledger entries posted before the statement date.
                        SetFilter("Posting Date", '%1..', ToDate + 1);
                    end;
                }
                dataitem("Balance Forward"; "Integer")
                {
                    DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                    column(Balance_Forward_ID; Balance_Forward_ID)
                    {
                    }
                    column(FromDate___1; Format(FromDate - 1))
                    {
                    }
                    column(BalanceToPrint_Control39; BalanceToPrint)
                    {
                    }
                    column(Balance_ForwardCaption; Balance_ForwardCaptionLbl)
                    {
                    }
                    column(Bal_FwdCaption; Bal_FwdCaptionLbl)
                    {
                    }
                    column(StatementStyle; Format(StatementStyle, 0, 2))
                    {
                    }

                    trigger OnAfterGetRecord()
                    begin
                        Balance_Forward_ID += 1;
                        if (StatementStyle <> StatementStyle::Balance) then
                            CurrReport.Break;
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(Balance_Forward_ID);
                    end;
                }
                dataitem(OpenItem; "Integer")
                {
                    DataItemTableView = SORTING(Number);
                    column(OpenItem_ID; OpenItem_ID)
                    {
                    }
                    column(Cust__Ledger_Entry___Document_No__; "Cust. Ledger Entry"."Document No.")
                    {
                    }
                    column(Cust__Ledger_Entry___Posting_Date_; Format("Cust. Ledger Entry"."Posting Date"))
                    {
                    }
                    column(GetTermsString__Cust__Ledger_Entry__; GetTermsString("Cust. Ledger Entry"))
                    {
                    }
                    column(Cust__Ledger_Entry___Document_Type_; "Cust. Ledger Entry"."Document Type")
                    {
                    }
                    column(Cust__Ledger_Entry___Remaining_Amount_; "Cust. Ledger Entry"."Remaining Amount")
                    {
                    }
                    column(Cust__Ledger_Entry___Remaining_Amount__Control47; -"Cust. Ledger Entry"."Remaining Amount")
                    {
                    }
                    column(BalanceToPrint_Control48; BalanceToPrint)
                    {
                    }
                    column(Cust__Ledger_Entry___External_Document_No__; "Cust. Ledger Entry"."External Document No.")
                    {
                    }

                    trigger OnAfterGetRecord()
                    begin
                        OpenItem_ID += 1;
                        "Cust. Ledger Entry".Get(LedgEntryNo[Number]);
                        if (Customer."Currency Code" = '') and ("Cust. Ledger Entry"."Currency Code" = '') then
                            "Cust. Ledger Entry"."Remaining Amount" := LedgEntryRemAmt[Number]
                        else
                            "Cust. Ledger Entry"."Remaining Amount" :=
                              Round(
                                CurrExchRate.ExchangeAmtFCYToFCY(
                                  "Cust. Ledger Entry"."Posting Date",
                                  "Cust. Ledger Entry"."Currency Code",
                                  Customer."Currency Code",
                                  LedgEntryRemAmt[Number]),
                                Currency."Amount Rounding Precision");

                        if AgingMethod <> AgingMethod::None then begin
                            case AgingMethod of
                                AgingMethod::"Due Date":
                                    AgingDate := "Cust. Ledger Entry"."Due Date";
                                AgingMethod::"Trans Date":
                                    AgingDate := "Cust. Ledger Entry"."Posting Date";
                                AgingMethod::"Doc Date":
                                    AgingDate := "Cust. Ledger Entry"."Document Date";
                            end;
                            i := 0;
                            while AgingDate <= PeriodEndingDate[i + 1] do
                                i := i + 1;
                            if i = 0 then
                                i := 1;
                            AmountDue[i] := "Cust. Ledger Entry"."Remaining Amount";
                            TempAmountDue[i] := TempAmountDue[i] + AmountDue[i];
                        end;

                        if StatementStyle = StatementStyle::"Open Item" then begin
                            BalanceToPrint := BalanceToPrint + "Cust. Ledger Entry"."Remaining Amount";
                            if "Cust. Ledger Entry"."Remaining Amount" >= 0 then
                                DebitBalance := DebitBalance + "Cust. Ledger Entry"."Remaining Amount"
                            else
                                CreditBalance := CreditBalance + "Cust. Ledger Entry"."Remaining Amount";
                        end;
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(OpenItem_ID);
                        if (LedgEntryLast = 0) or
                           ((StatementStyle = StatementStyle::Balance) and
                            (AgingMethod = AgingMethod::None))
                        then
                            CurrReport.Break
                        else begin
                            SetRange(Number, 1, LedgEntryLast);
                        end;
                    end;
                }
                dataitem(CustLedgerEntry4; "Cust. Ledger Entry")
                {
                    DataItemLink = "Customer No." = FIELD("No.");
                    DataItemLinkReference = Customer;
                    DataItemTableView = SORTING("Customer No.", "Posting Date");
                    column(CustLedgerEntry4_ID; CustLedgerEntry4_ID)
                    {
                    }
                    column(CustLedgerEntry4__Document_No__; "Document No.")
                    {
                    }
                    column(CustLedgerEntry4__Posting_Date_; Format("Posting Date"))
                    {
                    }
                    column(GetTermsString_CustLedgerEntry4_; GetTermsString(CustLedgerEntry4))
                    {
                    }
                    column(CustLedgerEntry4__Document_Type_; "Document Type")
                    {
                    }
                    column(CustLedgerEntry4_Amount; Amount)
                    {
                    }
                    column(Amount; -Amount)
                    {
                    }
                    column(BalanceToPrint_Control55; BalanceToPrint)
                    {
                    }
                    column(CustLedgerEntry4__External_Document_No__; "External Document No.")
                    {
                    }

                    trigger OnAfterGetRecord()
                    begin
                        CustLedgerEntry4_ID += 1;
                        CalcFields(Amount, "Amount (LCY)");
                        if (Customer."Currency Code" = '') and ("Cust. Ledger Entry"."Currency Code" = '') then
                            Amount := "Amount (LCY)"
                        else
                            Amount :=
                              Round(
                                CurrExchRate.ExchangeAmtFCYToFCY(
                                  "Posting Date",
                                  "Currency Code",
                                  Customer."Currency Code",
                                  Amount),
                                Currency."Amount Rounding Precision");

                        BalanceToPrint := BalanceToPrint + Amount;
                        if Amount >= 0 then
                            DebitBalance := DebitBalance + Amount
                        else
                            CreditBalance := CreditBalance + Amount;
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(CustLedgerEntry4_ID);
                        if (StatementStyle <> StatementStyle::Balance) then
                            CurrReport.Break;
                        SetRange("Posting Date", FromDate, ToDate);
                    end;
                }
                dataitem(EndOfCustomer; "Integer")
                {
                    DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                    column(StatementComplete; StatementComplete)
                    {
                    }

                    trigger OnAfterGetRecord()
                    begin
                        StatementComplete := true;
                        if UpdateNumbers and (not CurrReport.Preview) then begin
                            Customer.Modify; //  just update the Last Statement No
                            Commit;
                        end;
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    HeaderFooter_ID += 1;
                end;

                trigger OnPreDataItem()
                begin
                    Clear(HeaderFooter_ID);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Customer_ID += 1;
                CurrReport.Language := Language.GetLanguageIdOrDefault("Language Code");

                DebitBalance := 0;
                CreditBalance := 0;
                Clear(AmountDue);
                Clear(TempAmountDue);
                Print := false;
                if AllHavingBalance then begin
                    SetRange("Date Filter", 0D, ToDate);
                    CalcFields("Net Change");
                    Print := "Net Change" <> 0;
                end;
                if (not Print) and AllHavingEntries then begin
                    "Cust. Ledger Entry".Reset;
                    if (StatementStyle = StatementStyle::Balance) then begin
                        "Cust. Ledger Entry".SetCurrentKey("Customer No.", "Posting Date");
                        "Cust. Ledger Entry".SetRange("Posting Date", FromDate, ToDate);
                    end else begin
                        "Cust. Ledger Entry".SetCurrentKey("Customer No.", Open);
                        "Cust. Ledger Entry".SetRange(Open, true);
                    end;
                    "Cust. Ledger Entry".SetRange("Customer No.", "No.");
                    Print := "Cust. Ledger Entry".Find('-');
                end;
                if not Print then
                    CurrReport.Skip;

                if "Currency Code" = '' then begin
                    Clear(Currency);
                    CurrencyDesc := '';
                end else begin
                    Currency.Get("Currency Code");
                    CurrencyDesc := StrSubstNo(Text013, Currency.Description);
                end;

                if (StatementStyle = StatementStyle::Balance) then begin
                    SetRange("Date Filter", 0D, FromDate - 1);
                    CalcFields("Net Change (LCY)");
                    if "Currency Code" = '' then
                        BalanceToPrint := "Net Change (LCY)"
                    else
                        BalanceToPrint := CurrExchRate.ExchangeAmtFCYToFCY(FromDate - 1, '', "Currency Code", "Net Change (LCY)");
                    SetRange("Date Filter");
                end else
                    BalanceToPrint := 0;

                /* Update Statement Number so it can be printed on the document. However,
                  defer actually updating the customer file until the statement is complete. */
                if "Last Statement No." >= 9999 then
                    "Last Statement No." := 1
                else
                    "Last Statement No." := "Last Statement No." + 1;

                FormatAddress.Customer(CustomerAddress, Customer);
                LedgEntryLast := 0;
                StatementComplete := false;

                if LogInteraction then
                    if not CurrReport.Preview then
                        SegManagement.LogDocument(
                          7, Format(Customer."Last Statement No."), 0, 0, DATABASE::Customer, "No.", "Salesperson Code",
                          '', Text012 + Format(Customer."Last Statement No."), '');

            end;

            trigger OnPreDataItem()
            begin
                Clear(Customer_ID);


                /* remove user-entered date filter; info now in FromDate & ToDate */
                SetRange("Date Filter");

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
                    field(AllHavingEntries; AllHavingEntries)
                    {
                        Caption = 'Print All with Entries';
                        ApplicationArea = All;
                    }
                    field(AllHavingBalance; AllHavingBalance)
                    {
                        Caption = 'Print All with Balance';
                        ApplicationArea = All;
                    }
                    field(UpdateNumbers; UpdateNumbers)
                    {
                        Caption = 'Update Statement No.';
                        ApplicationArea = All;
                    }
                    field(PrintCompany; PrintCompany)
                    {
                        Caption = 'Print Company Address';
                        ApplicationArea = All;
                    }
                    field(StatementStyle; StatementStyle)
                    {
                        Caption = 'Statement Style';
                        OptionCaption = 'Open Item,Balance';
                        ApplicationArea = All;
                    }
                    field(AgingMethod; AgingMethod)
                    {
                        Caption = 'Aged By';
                        OptionCaption = 'None,Due Date,Trans Date,Doc Date';
                        ApplicationArea = All;
                    }
                    field(PeriodCalculation; PeriodCalculation)
                    {
                        Caption = 'Length of Aging Periods';
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            if (AgingMethod <> AgingMethod::None) and (PeriodCalculation = '') then
                                Error('You must enter a Length of Aging Periods if you select aging.');
                        end;
                    }
                    field(LogInteraction; LogInteraction)
                    {
                        Caption = 'Log Interaction';
                        Enabled = LogInteractionEnable;
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }

        trigger OnInit()
        begin
            LogInteractionEnable := true;
        end;

        trigger OnOpenPage()
        begin
            if (not AllHavingEntries) and (not AllHavingBalance) then
                AllHavingBalance := true;

            LogInteraction := SegManagement.FindInteractTmplCode(7) <> '';
            LogInteractionEnable := LogInteraction;
        end;
    }

    labels
    {
    }

    trigger OnInitReport()
    begin
        //>> QIX01.01.01_MBE Start
        CompanyInformation.Get('');
        //here is the missing line
        CompanyInformation.CalcFields(Picture);
        //<< QIX01.01.01_MBE End
    end;

    trigger OnPreReport()
    begin
        if (not AllHavingEntries) and (not AllHavingBalance) then
            Error(Text000);
        if UpdateNumbers and (CurrReport.Preview) then
            Error(Text001);
        FromDate := Customer.GetRangeMin("Date Filter");
        ToDate := Customer.GetRangeMax("Date Filter");

        if (StatementStyle = StatementStyle::Balance) and (FromDate = ToDate) then
            Error(Text002 + ' '
                  + Text003);

        if (AgingMethod <> AgingMethod::None) and (PeriodCalculation = '') then
            Error(Text004);

        if PrintCompany then begin
            CompanyInformation.Get('');
            FormatAddress.Company(CompanyAddress, CompanyInformation);
        end else
            Clear(CompanyAddress);
        AgingDaysText := '';
        if (AgingMethod <> AgingMethod::None) then begin
            AgingHead[1] := Text006;
            PeriodEndingDate[1] := ToDate;
            if (AgingMethod = AgingMethod::"Due Date") then begin
                PeriodEndingDate[2] := PeriodEndingDate[1];
                for i := 3 to 4 do
                    PeriodEndingDate[i] := CalcDate('-(' + PeriodCalculation + ')', PeriodEndingDate[i - 1]);
                AgingDaysText := Text007;
                AgingHead[2] := Text008 + ' '
                                + Format(PeriodEndingDate[1] - PeriodEndingDate[3])
                                + Text009;
            end else begin
                for i := 2 to 4 do
                    PeriodEndingDate[i] := CalcDate('-(' + PeriodCalculation + ')', PeriodEndingDate[i - 1]);
                AgingDaysText := Text010;
                AgingHead[2] := Format(PeriodEndingDate[1] - PeriodEndingDate[2] + 1)
                                + ' - '
                                + Format(PeriodEndingDate[1] - PeriodEndingDate[3])
                                + Text009;
            end;
            PeriodEndingDate[5] := 0D;
            AgingHead[3] := Format(PeriodEndingDate[1] - PeriodEndingDate[3] + 1)
                            + ' - '
                            + Format(PeriodEndingDate[1] - PeriodEndingDate[4])
                            + Text009;
            AgingHead[4] := Text011 + ' '
                            + Format(PeriodEndingDate[1] - PeriodEndingDate[4])
                            + Text009;
        end;
    end;

    var
        CompanyInformation: Record "Company Information";
        Currency: Record Currency;
        CurrExchRate: Record "Currency Exchange Rate";
        Language: Codeunit Language;
        FormatAddress: Codeunit "Format Address";
        StatementStyle: Option "Open Item",Balance;
        AllHavingEntries: Boolean;
        AllHavingBalance: Boolean;
        UpdateNumbers: Boolean;
        AgingMethod: Option "None","Due Date","Trans Date","Doc Date";
        PrintCompany: Boolean;
        PeriodCalculation: Code[10];
        Print: Boolean;
        FromDate: Date;
        ToDate: Date;
        AgingDate: Date;
        LogInteraction: Boolean;
        CustomerAddress: array[8] of Text[50];
        CompanyAddress: array[8] of Text[50];
        BalanceToPrint: Decimal;
        DebitBalance: Decimal;
        CreditBalance: Decimal;
        ClosingAmount: Decimal;
        AgingHead: array[4] of Text[14];
        AmountDue: array[4] of Decimal;
        AgingDaysText: Text[16];
        PeriodEndingDate: array[5] of Date;
        StatementComplete: Boolean;
        i: Integer;
        LedgEntryLast: Integer;
        LedgEntryNo: array[9999] of Integer;
        LedgEntryDate: array[9999] of Date;
        LedgEntryRemAmt: array[9999] of Decimal;
        CurrencyDesc: Text[80];
        SegManagement: Codeunit SegManagement;
        Text000: Label 'You must select either All with Entries or All with Balance.';
        Text001: Label 'You must print statements if you want to update statement numbers.';
        Text002: Label 'You must enter a range of dates (not just one date) in the';
        Text003: Label 'Date Filter if you want to print Balance Forward Statements.';
        Text004: Label 'You must enter a Length of Aging Periods if you select aging.';
        Text005: Label 'Aged statements have limit of %1 open ledger entries per customer.';
        Text006: Label 'Current';
        Text007: Label 'Days overdue:';
        Text008: Label 'Up To';
        Text009: Label ' Days';
        Text010: Label 'Days old:';
        Text011: Label 'Over';
        Text012: Label 'Statement ';
        Text013: Label '(All amounts are in %1)';
        [InDataSet]
        LogInteractionEnable: Boolean;
        Customer_ID: Integer;
        HeaderFooter_ID: Integer;
        AfterStmntDateEntry_ID: Integer;
        Balance_Forward_ID: Integer;
        OpenItem_ID: Integer;
        CustLedgerEntry4_ID: Integer;
        STATEMENTCaptionLbl: Label 'STATEMENT';
        Statement_Date_CaptionLbl: Label 'Statement Date:';
        Account_Number_CaptionLbl: Label 'Account Number:';
        Page_CaptionLbl: Label 'Page:';
        RETURN_THIS_PORTION_OF_STATEMENT_WITH_YOUR_PAYMENT_CaptionLbl: Label 'RETURN THIS PORTION OF STATEMENT WITH YOUR PAYMENT.';
        Amount_RemittedCaptionLbl: Label 'Amount Remitted';
        Cust__Ledger_Entry___Document_No__CaptionLbl: Label 'Document';
        Cust__Ledger_Entry___Posting_Date_CaptionLbl: Label 'Date';
        GetTermsString__Cust__Ledger_Entry__CaptionLbl: Label 'Terms';
        Cust__Ledger_Entry___Document_Type_CaptionLbl: Label 'Code';
        Cust__Ledger_Entry___Remaining_Amount_CaptionLbl: Label 'Debits';
        Cust__Ledger_Entry___Remaining_Amount__Control47CaptionLbl: Label 'Credits';
        BalanceToPrint_Control48CaptionLbl: Label 'Balance';
        Email__draught_thebeerstore_caCaptionLbl: Label 'Email: draught@thebeerstore.ca';
        TOLL_FREE__1_800_668_4718CaptionLbl: Label 'TOLL FREE: 1.800.668.4718';
        PHONE__905_829_9015__FAX__905_829_9054CaptionLbl: Label 'PHONE: 905 829-9015  FAX: 905 829-9054';
        GST_REGISTRATION_NO__R120989330CaptionLbl: Label 'GST REGISTRATION NO. R120989330';
        External_Doc_No_CaptionLbl: Label 'External Doc No.';
        Statement_BalanceCaptionLbl: Label 'Statement Balance';
        Statement_BalanceCaption_Control25Lbl: Label 'Statement Balance';
        Statement_Aging_CaptionLbl: Label 'Statement Aging:';
        Aged_amounts_CaptionLbl: Label 'Aged amounts:';
        Balance_ForwardCaptionLbl: Label 'Balance Forward';
        Bal_FwdCaptionLbl: Label 'Bal Fwd';
        TempAmountDue: array[4] of Decimal;

    procedure UpdateOpenLedgEntry(No: Integer; Date: Date; Amount: Decimal)
    var
        i: Integer;
        j: Integer;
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

    procedure GetTermsString(var CustLedgerEntry: Record "Cust. Ledger Entry"): Text[250]
    var
        InvoiceHeader: Record "Sales Invoice Header";
        PaymentTerms: Record "Payment Terms";
    begin
        with CustLedgerEntry do begin
            if ("Document No." = '') or ("Document Type" <> "Document Type"::Invoice) then
                exit('');

            if InvoiceHeader.ReadPermission then begin
                if InvoiceHeader.Get("Document No.") then begin
                    if PaymentTerms.Get(InvoiceHeader."Payment Terms Code") then begin
                        if PaymentTerms.Description <> '' then
                            exit(PaymentTerms.Description)
                        else
                            exit(InvoiceHeader."Payment Terms Code");
                    end else
                        exit(InvoiceHeader."Payment Terms Code");
                end;
            end;

        end;

        if Customer."Payment Terms Code" <> '' then begin
            if PaymentTerms.Get(Customer."Payment Terms Code") then begin
                if PaymentTerms.Description <> '' then
                    exit(PaymentTerms.Description)
                else
                    exit(Customer."Payment Terms Code");
            end else
                exit(Customer."Payment Terms Code");
        end;

        exit('');
    end;
}

