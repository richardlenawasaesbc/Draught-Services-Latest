tableextension 50002 "QIX Cust. Ledger Entry" extends "Cust. Ledger Entry"
{
    // //CD  Customer Deposits
    //       Added new fields with code on new fields
    //       Added a new global variable
    //       Added global text constants
    //       Add Key: Apply-to Deposit Entry No.,Entry No.
    // //CD37.02  Added new field... Applied Deposit Entry No.
    //            See posting code to enter this value when Deposits are applied
    //            Works with the Aged Receivables report to allow displayed Deposits to be
    //               date sensitive too.
    // 
    // AXJST00006 - Prepaid Bank Deposits
    //   09/01/04 - Added new field Reference No., code 20
    // 
    // QIX01.01.01 18/05/2015 1CF_MBE Upgrade to NAV2015
    //                               Function created for Gen. Jnl.-Post Line codeunit functionality
    //                                 IsgblnCashReceipt(SetgblnCashReceipt : Boolean)
    fields
    {
        field(50000; "QIX Reference No."; Code[35])
        {
            Caption = 'Reference No.';
            Description = 'AXJST00006';
        }
        field(60101; "QIX Apply-to Deposit Entry No."; Integer)
        {
            Caption = 'Apply-to Deposit Entry No.';
            TableRelation = "QIX Deposit Entry"."Entry No." WHERE("Customer No." = FIELD("Customer No."),
                                                                   Closed = CONST(false));

            trigger OnValidate()
            begin
                DepositAmt := 0;
                PartialAmt := false;
                if "Document Type" <> "Document Type"::Invoice then
                    Error(CDText005);

                if "Remaining Amt. (LCY)" = 0 then
                    Error(CDText005);

                if "QIX Apply-to Deposit Entry No." <> 0 then begin
                    CustLedgEntryT.SetCurrentKey("QIX Apply-to Deposit Entry No.", "Entry No.");
                    CustLedgEntryT.SetRange("QIX Apply-to Deposit Entry No.", "QIX Apply-to Deposit Entry No.");
                    CustLedgEntryT.SetFilter("Entry No.", '<>%1', "Entry No.");
                    if CustLedgEntryT.Find('-') then
                        Error(CDText010);

                    DepositEntryT.SetRange("Entry No.", "QIX Apply-to Deposit Entry No.");
                    DepositEntryT.SetRange("Customer No.", "Customer No.");
                    if DepositEntryT.Find('-') then begin
                        if DepositEntryT."Currency Code" <> "Currency Code" then
                            Error(CDText006);
                        DepositEntryT.CalcFields("Deposit Amt. Applied");
                        if DepositEntryT."Deposit Amt. Applied" <> 0 then
                            if DepositEntryT."Deposit Amt. Applied" = DepositEntryT."Remaining Amount" then
                                Error(CDText012)
                            else
                                Message(CDText011);
                        DepositAmt := DepositEntryT."Remaining Amount" * -1;     //make positive for comparison
                        if DepositAmt > "Remaining Amt. (LCY)" then begin
                            if not Confirm(CDText007 +
                                           CDText008 +
                                           CDText009, false) then begin
                                "QIX Apply-to Deposit Entry No." := xRec."QIX Apply-to Deposit Entry No.";
                                exit;
                            end else
                                "QIX Apply-to Deposit Amount" := DepositEntryT."Remaining Amount" - DepositEntryT."Deposit Amt. Applied";
                        end else
                            "QIX Apply-to Deposit Amount" := DepositEntryT."Remaining Amount" - DepositEntryT."Deposit Amt. Applied";
                    end else
                        Error(CDText002);
                    "QIX Update Posted Invoice" := true;    /*Default*/
                end else begin
                    "QIX Apply-to Deposit Amount" := 0;
                    "QIX Update Posted Invoice" := false;
                end;

            end;
        }
        field(60102; "QIX Apply-to Deposit Amount"; Decimal)
        {
            Caption = 'Apply-to Deposit Amount';

            trigger OnValidate()
            begin

                DepositAmt := 0;
                if "QIX Apply-to Deposit Entry No." = 0 then begin
                    if "QIX Apply-to Deposit Amount" <> 0 then
                        Error(CDText000);
                end else begin
                    if "QIX Apply-to Deposit Amount" > 0 then
                        Error(CDText001);
                    if not DepositEntryT.Get("QIX Apply-to Deposit Entry No.") then
                        Error(CDText002)
                    else begin
                        DepositEntryT.CalcFields("Deposit Amt. Applied");
                        if DepositEntryT."Deposit Amt. Applied" <> 0 then
                            if DepositEntryT."Deposit Amt. Applied" + "QIX Apply-to Deposit Amount" < DepositEntryT."Remaining Amount" then
                                Error(CDText012)
                            else
                                Message(CDText011);

                        if "QIX Apply-to Deposit Amount" < DepositEntryT."Remaining Amount" then
                            Error(CDText003)
                        else begin
                            DepositAmt := DepositEntryT."Remaining Amount" * -1;     //make positive for comparison
                            if DepositAmt > "Remaining Amt. (LCY)" then
                                if not Confirm(CDText007 +
                                               CDText008 +
                                               CDText009, false) then begin
                                    "QIX Apply-to Deposit Amount" := xRec."QIX Apply-to Deposit Amount";
                                    exit;
                                end;
                        end;
                    end;
                end;
            end;
        }
        field(60103; "QIX Update Posted Invoice"; Boolean)
        {
            Caption = 'Update Posted Invoice';
        }
        field(60122; "QIX Deposit Correction"; Boolean)
        {
            Caption = 'Deposit Correction';
            Editable = false;
        }
        field(60123; "QIX Applied Deposit Entry No."; Integer)
        {
            Caption = 'Applied Deposit Entry No.';
        }
    }
    keys
    {
        key(QIX1; "External Document No.", "Posting Date")
        {
            Enabled = false;
        }
        key(QIX2; "QIX Applied Deposit Entry No.")
        {
        }
    }
    var
        DepositEntryT: Record "QIX Deposit Entry";
        DepositAmt: Decimal;
        CustLedgEntryT: Record "Cust. Ledger Entry";
        PartialAmt: Boolean;
        CDText000: Label 'You must enter the Deposit Entry No. first.';
        CDText001: Label 'The Deposit Amount to apply must be a negative amount.';
        CDText002: Label 'The Deposit Entry No. is not valid.';
        CDText003: Label 'You can not enter an amount greater than what is remaining on the deposit.';
        CDText005: Label 'You can only apply deposits to invoices with a remaining $ value.';
        CDText006: Label 'The ledger line Currency Code must match the Deposit Entry Currency Code.';
        CDText007: Label 'The Deposit amount is more than what is remaining on the invoice. \';
        CDText008: Label 'If you continue the deposit amount not applied will become a payment on account. \';
        CDText009: Label 'Do you wish to continue?';
        CDText010: Label 'You can only apply deposits to invoices one at a time.';
        CDText011: Label 'The deposit you have selected is already applied to Sales Orders.  Continue with caution.';
        CDText012: Label 'The deposit is fully applied to Sales Orders.  Select a different deposit or remove the deposit from the sales orders.';
}