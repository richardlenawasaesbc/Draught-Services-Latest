tableextension 50021 "QIX Sales Header" extends "Sales Header"
{
    // //CD  Customer Deposits - Add five new fields
    //       Two new Keys
    //       Add Drill down form ID of "Sales List" on Table Properties
    //       Add several new global variables
    //       Added TextConstants
    //       Add the new reports 14004490 & 14004491 to the Report(Document) selection
    // //CD37.02  Additional code when editing the Deposit
    //            Added a new flow field called Posted Deposits.  This can be added to the
    //            Deposit tab on the Sales Order Header to view the total amount of deposits posted
    //               to this specific Sales Order No..  ...NOTE... this does not imply that the
    //               deposits are automatically applied.  Multiple deposits to the same sales order
    //               need to be manually applied from the customer ledger area.  You do have the
    //               option to automatically apply the first deposit.  See the new field on the
    //               Deposit Setup table called "Auto Apply First Deposit".
    // 
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Chain Codes to the table
    //            - Added code to pull Chain Codes from Customer Card when Sell-to Customer No. is validated
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added new field Service Type
    //            - Added code to pull Service Type from Customer Card when Sell-to Customer No. is validated
    //            - Added new field Blanket Order No., code 20
    // 
    // AXJST00020 - Installation Code
    //   09/01/04 - Added new field Installation Code, code 10
    // 
    // AXJST00022 - Blanket Sales Order Requirements
    //   09/01/04 - Added new fields Delivery Date, Frequency, Taps, No. of Stations/Bars, Access Time
    // 
    // AXVBDS0008 - Changes to blanket sales orders
    //   20041103 - two new integer fields added to the table - Day No and Call No
    // 
    // AXMAC00015 - Add "License No." to Blanket Sales Order
    //   20041124 - Added field "License No." filled with "Search Name" from Sell-To Cust.
    // 
    // AXJSTDS00018 - Add field Exclude From Route List to Blanket Order
    //   200412/01 - Added new field Exclude From Route List, boolean
    // 
    // AXJSTDS00027 - Default Ship Date from Doc Date
    //   20050324 - Added code to Default Shipment Date to Posting date or Document date
    // 
    // AX00031LEL   - Handheld Integration
    //   2007/07/30 - Added new field 23025975 Processed (Boolean)
    //              - Added new key: Processed
    //              - Added code to set Processed to FALSE if record is modified
    // 
    // 20161021 QIX-1608 AKB: Added flowfields "CC PreAuth Amount", "CC PreAuth Status", "CC PreAuth Date", "CC PreAuth Time"
    // QIX03.01.04 DQZ 20200909: Add new options 'C','D' to Frequency Field
    DrillDownPageID = "Sales List";
    fields
    {

        modify("Document Date")
        {
            trigger OnAfterValidate()
            begin
                //<AXJSTDS00027>
                if ("Document Type" = "Document Type"::Order) or ("Document Type" = "Document Type"::Invoice) then
                    Validate("Shipment Date", "Document Date");
                //</AXJSTDS00027>
            end;
        }

        modify("External Document No.")
        {
            trigger OnBeforeValidate()
            var
                lrecSalesHeader: Record "Sales Header";
                lrecSalesShipmentHeader: Record "Sales Shipment Header";
                lrecSalesInvoiceHeader: Record "Sales Invoice Header";
                lrecSalesCrMemoHeader: Record "Sales Cr.Memo Header";
            begin
                //<AXVB>
                lrecSalesHeader.SetRange("External Document No.", "External Document No.");
                if lrecSalesHeader.FindFirst() then
                    Error(FieldCaption("External Document No.") + ' ' + "External Document No." + ' has already been used on ' +
                          Format(lrecSalesHeader."Document Type") + ' ' + lrecSalesHeader."No." + '.');

                lrecSalesShipmentHeader.SetRange("External Document No.", "External Document No.");
                if lrecSalesShipmentHeader.FindFirst() then
                    Error(FieldCaption("External Document No.") + ' ' + "External Document No." + ' has already been used on ' +
                          'Posted Sales Shipment ' + lrecSalesShipmentHeader."No." + '.');

                lrecSalesInvoiceHeader.SetRange("External Document No.", "External Document No.");
                if lrecSalesInvoiceHeader.FindFirst() then
                    Error(FieldCaption("External Document No.") + ' ' + "External Document No." + ' has already been used on ' +
                          'Posted Sales Invoice ' + lrecSalesInvoiceHeader."No." + '.');

                lrecSalesCrMemoHeader.SetRange("External Document No.", "External Document No.");
                if lrecSalesCrMemoHeader.FindFirst() then
                    Error(FieldCaption("External Document No.") + ' ' + "External Document No." + ' has already been used on ' +
                          'Posted Sales Credit Memo ' + lrecSalesCrMemoHeader."No." + '.');
                //</AXVB>
            end;
        }

        field(50000; "QIX Chain Codes"; Code[20])
        {
            Caption = 'Chain Codes';
            Description = 'AXJST00003';
            TableRelation = Customer;
        }
        field(50001; "QIX Service Type"; Option)
        {
            Caption = 'Service Type';
            Description = 'AXJST00004';
            OptionCaption = ' ,Prepaid,Regular,COR';
            OptionMembers = " ",Prepaid,Regular,COR;
        }
        field(50002; "QIX Blanket Order No."; Code[20])
        {
            Caption = 'Blanket Order No.';
            Description = 'AXJST00004';
        }
        field(50003; "QIX Installation Code"; Code[10])
        {
            Caption = 'Installation Code';
            Description = 'AXJST00020';
        }
        field(50004; "QIX Delivery Day"; Integer)
        {
            Caption = 'Delivery Day';
            Description = 'AXJST00022';
        }
        field(50005; "QIX Frequency"; Option)
        {
            Caption = 'Frequency';
            Description = 'AXJST00022,QIX03.01.04';
            OptionCaption = ' ,A,B,C,D';
            OptionMembers = " ",A,B,C,D;
        }
        field(50006; "QIX Taps"; Integer)
        {
            Caption = 'Taps';
            Description = 'AXJST00022';
        }
        field(50007; "QIX No. of Stations/Bars"; Integer)
        {
            Caption = 'No. of Stations/Bars';
            Description = 'AXJST00022';
        }
        field(50008; "QIX Access Time"; Time)
        {
            Caption = 'Access Time';
            Description = 'AXJST00022';
        }
        field(50009; "QIX Day No."; Integer)
        {
            Caption = 'Day No.';
            Description = 'AXVBDS0008';
        }
        field(50010; "QIX Call No."; Integer)
        {
            Caption = 'Call No.';
            Description = 'AXVBDS0008';
        }
        field(50011; "QIX License No."; Code[100])
        {
            Caption = 'License No.';
            Description = 'AXMACDS00015';
        }
        field(50012; "QIX Exclude from Route List"; Boolean)
        {
            Caption = 'Exclude from Route List';
            Description = 'AXJSTDS00018';
        }
        field(60106; "QIX Last Processing DateTime"; DateTime)
        {
            Caption = 'Last Processing DateTime';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(60107; "QIX Last Error Code"; Code[50])
        {
            Caption = 'Last Error Code';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(60108; "QIX Last Error Text"; Text[250])
        {
            Caption = 'Last Error Text';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(60109; "QIX Card Charged"; Boolean)
        {
            Caption = 'Card Charged';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(60110; "QIX Deposit Amount"; Decimal)
        {
            CalcFormula = Sum("QIX Deposit Entry"."Remaining Amount" WHERE("Entry No." = FIELD("QIX Deposit Entry No.")));
            Caption = 'Deposit Amount';
            Description = 'CD Flow';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60111; "QIX Deposit Amount Applied"; Decimal)
        {
            Caption = 'Deposit Amount Applied';
            Description = 'CD';

            trigger OnValidate()
            begin

                //CD
                TestField(Status, Status::Open);
                //CD
                if "QIX Deposit Entry No." = 0 then
                    "QIX Deposit Amount Applied" := 0
                else begin
                    if "QIX Deposit Amount Applied" = 0 then
                        Error(CDText013);

                    DepositEntryT.Get("QIX Deposit Entry No.");
                    if DepositEntryT.Closed then
                        Error(CDText008);
                    AppliedDepositAmt := 0;
                    AppliedNo := 0;
                    SalesHeaderT.SetCurrentKey("QIX Deposit Entry No.", "Document Type", "No.");
                    SalesHeaderT.SetRange("Document Type", SalesHeaderT."Document Type"::Order);
                    SalesHeaderT.SetFilter("No.", '<>%1', "No.");
                    SalesHeaderT.SetRange("QIX Deposit Entry No.", "QIX Deposit Entry No.");
                    if SalesHeaderT.Find('-') then begin
                        AppliedNo := SalesHeaderT.Count;
                        repeat
                            AppliedDepositAmt := AppliedDepositAmt + SalesHeaderT."QIX Deposit Amount Applied";
                        until SalesHeaderT.Next = 0;
                        AppliedDepositAmt2 := AppliedDepositAmt + "QIX Deposit Amount Applied";
                        if AppliedDepositAmt2 < DepositEntryT."Remaining Amount" then begin
                            if not Confirm(CDText012) then begin
                                "QIX Deposit Amount Applied" := xRec."QIX Deposit Amount Applied";
                                exit;
                            end else
                                "QIX Deposit Amount Applied" := DepositEntryT."Remaining Amount" + (AppliedDepositAmt * -1);

                        end else begin
                            if not Confirm(CDText011, false) then begin
                                "QIX Deposit Entry No." := xRec."QIX Deposit Entry No.";
                                exit;
                            end else
                                if AppliedDepositAmt2 < DepositEntryT."Remaining Amount" then begin
                                    "QIX Deposit Posting Date" := DepositEntryT."Posting Date";
                                    "QIX Deposit Amount" := DepositEntryT."Remaining Amount";
                                    "QIX Deposit Document No." := DepositEntryT."Document No.";
                                    "QIX Deposit Amount Applied" := DepositEntryT."Remaining Amount" + (AppliedDepositAmt * -1);
                                end;
                        end;
                    end else begin
                        if "QIX Deposit Amount Applied" <= DepositEntryT."Remaining Amount" then begin
                            "QIX Deposit Amount Applied" := DepositEntryT."Remaining Amount";
                            Message('The Applied amount can not be more then the remaining amount on the Deposit.');
                        end;
                    end;
                end;
                //end CD
            end;
        }
        field(60112; "QIX Deposit Entry No."; Integer)
        {
            Caption = 'Deposit Entry No.';
            Description = 'CD TableRelat';
            TableRelation = "QIX Deposit Entry"."Entry No." where("Customer No." = field("Sell-to Customer No."),
                                                                   Closed = const(false));

            trigger OnValidate()
            var
                CustLedgEntry: Record "Cust. Ledger Entry";
            begin

                //CD
                TestField(Status, Status::Open);
                if "QIX Deposit Entry No." = 0 then begin
                    if xRec."QIX Deposit Entry No." <> 0 then begin
                        if not Confirm(CDText000) then begin
                            "QIX Deposit Entry No." := xRec."QIX Deposit Entry No.";
                            exit;
                        end else begin
                            "QIX Deposit Amount" := 0;
                            "QIX Deposit Posting Date" := 0D;
                            "QIX Deposit Document No." := '';
                            "QIX Deposit Amount Applied" := 0;
                            "QIX Deposit Correction" := false;
                            "QIX Deposit Bank Account" := '';
                            if ("QIX Deposit Jnl Line No." <> 0) and ("QIX Deposit Entry Posted" = true) then begin
                                if not Confirm(CDText006, false) then
                                    Error(CDText007);
                            end else begin
                                "QIX Deposit Jnl Line No." := 0;
                                "QIX Deposit Entry Posted" := false;
                            end;
                        end;
                    end else begin
                        Clear("QIX Deposit Amount");
                        Clear("QIX Deposit Posting Date");
                        Clear("QIX Deposit Document No.");
                        Clear("QIX Deposit Amount Applied");
                        "QIX Deposit Correction" := false;
                        "QIX Deposit Bank Account" := '';
                    end;
                end else begin     // Deposit Entry No. <> 0
                    DepositEntryT.Get("QIX Deposit Entry No.");
                    if DepositEntryT.Closed then
                        Error(CDText008);
                    CustLedgEntry.SetCurrentKey("QIX Applied Deposit Entry No.");
                    CustLedgEntry.SetRange("QIX Apply-to Deposit Entry No.", "QIX Deposit Entry No.");
                    if not CustLedgEntry.IsEmpty() then
                        Error(CDText016);

                    AppliedDepositAmt := 0;
                    AppliedNo := 0;
                    SalesHeaderT.SetCurrentKey("QIX Deposit Entry No.", "Document Type", "No.");
                    SalesHeaderT.SetRange("Document Type", SalesHeaderT."Document Type"::Order);
                    SalesHeaderT.SetFilter("No.", '<>%1', "No.");
                    SalesHeaderT.SetRange("QIX Deposit Entry No.", "QIX Deposit Entry No.");
                    if SalesHeaderT.Find('-') then begin
                        AppliedNo := SalesHeaderT.Count;
                        repeat
                            AppliedDepositAmt := AppliedDepositAmt + SalesHeaderT."QIX Deposit Amount Applied";
                        until SalesHeaderT.Next = 0;
                        if AppliedDepositAmt <= DepositEntryT."Remaining Amount" then begin
                            if AppliedNo = 1 then
                                Error(CDText009, SalesHeaderT."No.")
                            else
                                Error(CDText010);
                        end else begin
                            if not Confirm(CDText011) then begin
                                "QIX Deposit Entry No." := xRec."QIX Deposit Entry No.";
                                exit;
                            end else begin
                                "QIX Deposit Posting Date" := DepositEntryT."Posting Date";
                                "QIX Deposit Amount" := DepositEntryT."Remaining Amount";
                                "QIX Deposit Document No." := DepositEntryT."Document No.";
                                "QIX Deposit Amount Applied" := DepositEntryT."Remaining Amount" + (AppliedDepositAmt * -1);
                            end;
                        end;
                    end else begin
                        "QIX Deposit Posting Date" := DepositEntryT."Posting Date";
                        "QIX Deposit Amount" := DepositEntryT."Remaining Amount";
                        "QIX Deposit Document No." := DepositEntryT."Document No.";
                        "QIX Deposit Amount Applied" := DepositEntryT."Remaining Amount";
                    end;
                end;
            end;
        }
        field(60113; "QIX Deposit Posting Date"; Date)
        {
            CalcFormula = Lookup("QIX Deposit Entry"."Posting Date" WHERE("Entry No." = FIELD("QIX Deposit Entry No.")));
            Caption = 'Deposit Posting Date';
            Description = 'CD Flow';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60114; "QIX Deposit Document No."; Code[20])
        {
            CalcFormula = Lookup("QIX Deposit Entry"."Document No." WHERE("Entry No." = FIELD("QIX Deposit Entry No.")));
            Caption = 'Deposit Document No.';
            Description = 'CD Flow';
            FieldClass = FlowField;
        }
        field(60115; "QIX Deposit Entry"; Boolean)
        {
            Caption = 'Deposit Entry';

            trigger OnValidate()
            begin
                //CD
                TestField(Status, Status::Open);
                if "QIX Deposit Entry" = true then begin       //QIX Deposit Entry No. should be 0
                    if "QIX Deposit Entry No." <> 0 then begin
                        if not Confirm(CDText000, false) then
                            Error(CDText007)
                        else begin
                            "QIX Deposit Entry No." := 0;
                            "QIX Deposit Posting Date" := 0D;
                            "QIX Deposit Document No." := '';
                            "QIX Deposit Amount" := 0;
                            "QIX Deposit Amount Applied" := 0;
                        end;
                    end else        //Deposit Entry No. is 0
                        if xRec."QIX Deposit Entry" <> true then begin
                            "QIX Deposit Posting Date" := 0D;
                            "QIX Deposit Document No." := '';
                            "QIX Deposit Amount" := 0;
                            "QIX Deposit Amount Applied" := 0;
                        end;
                end else begin     //Deposit Entry is False ....  Deposit Entry No. may be 0 or <> 0
                    if xRec."QIX Deposit Entry" = true then
                        if ("QIX Deposit Entry Doc. No." <> '') or ("QIX Deposit Entry Amount" <> 0) then
                            if "QIX Deposit Jnl Line No." = 0 then begin
                                if not Confirm(CDText001, false) then begin
                                    "QIX Deposit Entry" := true;
                                    exit;
                                end else begin
                                    "QIX Deposit Entry Doc. No." := '';
                                    "QIX Deposit Entry Amount" := 0;
                                    "QIX Deposit Amount Applied" := 0;      //CD37.02
                                end;
                            end else begin
                                if not Confirm(CDText001, false) then begin
                                    "QIX Deposit Entry" := true;
                                    exit;
                                end else begin
                                    "QIX Deposit Entry Doc. No." := '';
                                    "QIX Deposit Entry Amount" := 0;
                                    "QIX Deposit Amount Applied" := 0;      //CD37.02
                                    DepositSetupT.Get;
                                    GenJnlLineT.LockTable;
                                    GenJnlLineT.SetRange("Journal Template Name", DepositSetupT."Journal Template Name");
                                    GenJnlLineT.SetRange("Journal Batch Name", DepositSetupT."Journal Batch Name");
                                    GenJnlLineT.SetRange("Line No.", "QIX Deposit Jnl Line No.");
                                    if GenJnlLineT.Find('-') then
                                        GenJnlLineT.Delete;
                                end;
                            end;
                end;
            end;
        }
        field(60116; "QIX Deposit Entry Doc. No."; Code[20])
        {
            Caption = 'Deposit Entry Doc. No.';

            trigger OnValidate()
            begin

                //CD
                TestField(Status, Status::Open);

                if "QIX Deposit Entry" then
                    if "QIX Deposit Entry Doc. No." = '' then
                        Error(CDText003);

                if ("QIX Deposit Entry Doc. No." <> xRec."QIX Deposit Entry Doc. No.") and (xRec."QIX Deposit Entry Doc. No." <> '') then
                    if ("QIX Deposit Jnl Line No." <> 0) and ("QIX Deposit Entry Posted" <> true) then
                        if not Confirm(CDText002, false) then begin
                            "QIX Deposit Entry Doc. No." := xRec."QIX Deposit Entry Doc. No.";
                            exit;
                        end else begin
                            DepositSetupT.Get;
                            GenJnlLineT.SetRange("Journal Template Name", DepositSetupT."Journal Template Name");
                            GenJnlLineT.SetRange("Journal Batch Name", DepositSetupT."Journal Batch Name");
                            GenJnlLineT.SetRange("Line No.", "QIX Deposit Jnl Line No.");
                            if GenJnlLineT.Find('-') then begin   //test for same amount ... same doc no.
                                if GenJnlLineT."Document No." <> "QIX Deposit Entry Doc. No." then begin
                                    GenJnlLineT."Document No." := "QIX Deposit Entry Doc. No.";
                                    GenJnlLineT.Modify;
                                end;
                            end;
                        end;
            end;
        }
        field(60117; "QIX Deposit Entry Amount"; Decimal)
        {
            Caption = 'Deposit Entry Amount';

            trigger OnValidate()
            begin

                //CD
                TestField(Status, Status::Open);

                if "QIX Deposit Entry" then begin
                    if "QIX Deposit Entry Amount" = 0 then
                        Error(CDText004);
                    if "QIX Deposit Entry Amount" > 0 then
                        Error(CDText005);
                end;
                if ("QIX Deposit Entry Amount" <> xRec."QIX Deposit Entry Amount") and (xRec."QIX Deposit Entry Amount" <> 0) then
                    if ("QIX Deposit Jnl Line No." <> 0) and ("QIX Deposit Entry Posted" <> true) then
                        if not Confirm(CDText002, false) then begin
                            "QIX Deposit Entry Amount" := xRec."QIX Deposit Entry Amount";
                            exit;
                        end else begin
                            DepositSetupT.Get;
                            GenJnlLineT.SetRange("Journal Template Name", DepositSetupT."Journal Template Name");
                            GenJnlLineT.SetRange("Journal Batch Name", DepositSetupT."Journal Batch Name");
                            GenJnlLineT.SetRange("Line No.", "QIX Deposit Jnl Line No.");
                            if GenJnlLineT.Find('-') then    //test for same amount
                                if GenJnlLineT.Amount <> "QIX Deposit Entry Amount" then begin
                                    GenJnlLineT.Amount := "QIX Deposit Entry Amount";
                                    GenJnlLineT.Modify;
                                end;
                        end;

                "QIX Deposit Amount Applied" := "QIX Deposit Entry Amount";
            end;
        }
        field(60119; "QIX Deposit Entry Posted"; Boolean)
        {
            Caption = 'Deposit Entry Posted';
            Editable = false;
        }
        field(60120; "QIX Deposit Jnl Line No."; Integer)
        {
            Caption = 'Deposit Jnl Line No.';
            Editable = false;
        }
        field(60122; "QIX Deposit Correction"; Boolean)
        {
            Caption = 'Deposit Correction';

            trigger OnValidate()
            var
                SalesLine: Record "Sales Line";
            begin

                //cd
                if "QIX Deposit Correction" = true then begin
                    TestField("QIX Deposit Entry No.");
                    Correction := true;
                    SalesLine.Reset;
                    SalesLine.SetRange("Document Type", "Document Type");
                    SalesLine.SetRange("Document No.", "No.");
                    if SalesLine.Count > 1 then
                        Error(CDText014)
                    else
                        if SalesLine.FindFirst() then
                            if SalesLine."No." <> '' then
                                if SalesLine.Type <> SalesLine.Type::"G/L Account" then
                                    Error(CDText015);
                end else begin
                    "QIX Deposit Bank Account" := '';
                    Correction := false;
                end;
            end;
        }
        field(60123; "QIX Deposit Bank Account"; Code[20])
        {
            Caption = 'Deposit Bank Account';
            TableRelation = "Bank Account";

            trigger OnValidate()
            var
                BankAcc: Record "Bank Account";
            begin
                //cd
                if "QIX Deposit Bank Account" <> '' then begin
                    TestField("QIX Deposit Correction", true);
                    BankAcc.Get("QIX Deposit Bank Account");
                    BankAcc.TestField(Blocked, false);
                end;
            end;
        }
        field(60124; "QIX Posted Deposits"; Decimal)
        {
            CalcFormula = Sum("QIX Deposit Entry".Amount WHERE("Sales Order No." = FIELD("No.")));
            Caption = 'Posted Deposits';
            Description = 'CD flowfield/lookup for total deposits against order';
            Editable = false;
            FieldClass = FlowField;
        }
        field(70015; "QIX Processed"; Boolean)
        {
            Caption = 'Processed';
            Description = 'AX00031LEL';
        }
    }
    keys
    {
        key(QIX1; "QIX Deposit Entry No.")
        {
            SumIndexFields = "QIX Deposit Amount Applied";
        }
        key(QIX2; "QIX Deposit Entry", "QIX Deposit Jnl Line No.")
        {
        }
        key(QIX3; "QIX Processed")
        {
        }
    }

    var
        lrecSalesHeader: Record "Sales Header";
        lrecSalesShipmentHeader: Record "Sales Shipment Header";
        lrecSalesInvoiceHeader: Record "Sales Invoice Header";
        lrecSalesCrMemoHeader: Record "Sales Cr.Memo Header";

    var
        DepositEntryT: Record "QIX Deposit Entry";
        DepositSetupT: Record "QIX Deposit Setup";
        GenJnlLineT: Record "Gen. Journal Line";
        SalesHeaderT: Record "Sales Header";
        AppliedDepositAmt: Decimal;
        AppliedDepositAmt2: Decimal;
        AppliedNo: Integer;
        CDText000: Label 'You will be removing Applied entry information.  Do you wish to continue?';
        CDText001: Label 'You will be removing the Deposit Entry information.  Do you wish to continue?';
        CDText002: Label 'This change will effect the Cash Receipts Journal.  Do you wish to proceed?';
        CDText003: Label 'Deposits must have a document number.';
        CDText004: Label 'Deposits must have a dollar value.';
        CDText005: Label 'Deposit amounts must be negative.';
        CDText006: Label 'A deposit was originally entered on this sales order.  Do you want to continue?';
        CDText007: Label 'The change has been stopped.';
        CDText008: Label 'Deposit entry is closed.';
        CDText009: Label 'The same deposit is applied to Sales Order No. %1.';
        CDText010: Label 'The same deposit is fully applied on other orders.';
        CDText011: Label 'The Deposit has been partially applied to another order.  Do you wish to continue?';
        CDText012: Label 'The Amount you entered plus other applications of this Deposit are greater than the Deposits remaining amount.  Do you want us to insert what is remaining?';
        CDText013: Label 'Please remove the deposit entry no. if you do not want to apply an amount.';
        CDText014: Label 'Correcting Deposit Orders can only have one sales line.';
        CDText015: Label 'The Correcting Deposit Order sales line Type must be type Account (G/L).';
        CDText016: Label 'The Deposit you have selected is applied to a customer ledger entry.  Select another deposit or remove the deposit from the customer ledger table.';
}

