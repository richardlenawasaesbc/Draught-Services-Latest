tableextension 50006 "QIX Gen. Journal Line" extends "Gen. Journal Line"
{
    // //CD  Customer Deposits  Added fields
    //       Code on Delete trigger
    //       Code on Modify trigger
    //       Code on Applies-to Doc. No. OnValidate and OnLookup
    //       Code on Document type checking for Deposit flag
    //       Code on Account Type
    //       New local function
    //       Add TextConstants
    // //CD 37.02  Add two new fields
    //             Make Sales Order No. field editable and make visible on Cash Receipts Journal form
    //             Added table relationship to the Sales Order No. field
    //             Remove code on the OnModify
    // 
    // AXJST00006 - Prepaid Bank Deposits
    //   09/02/04 - Added new field Reference No., code 20
    // 
    // 
    // //CD37.03     Added improved code from ver. 4 but had to rem some
    //               lines due to fields not present in this version
    // 
    // UPG2015 21/05/2015 1CF_MBE Upgrade to NAV2015
    //                         60100 Deposit on Order field added instead of Deposit Line
    // 
    // QIX01.036 Modify Bank Account Ledger Entry
    //   01.12
    //     20151216CST: add field "Source Document No." and add code to update "Source Document No."
    fields
    {

        modify("Account Type")
        {
            trigger OnBeforeValidate()
            begin
                //cd
                if "QIX Deposit" = true then
                    if "Account Type" <> "Account Type"::Customer then
                        Error(CDText005);
                //end
            end;
        }
        modify("Account No.")
        {
            trigger OnBeforeValidate()
            begin
                //CD4.0
                if "Account No." <> xRec."Account No." then
                    EditDepositFromSO(Rec);
            end;
        }

        modify("Document Type")
        {
            trigger OnBeforeValidate()
            begin
                //CD4.0
                if "Document Type" <> xRec."Document Type" then
                    EditDepositFromSO(Rec);
                //end CD4.0

                //CD
                if "QIX Deposit" = true then
                    if "Document Type" <> "Document Type"::Payment then
                        "QIX Deposit" := false;
                //end CD
            end;
        }

        modify("Document No.")
        {
            trigger OnAfterValidate()
            var
                lrecGenJournalTemplate: Record "Gen. Journal Template";
                FinancialManagementProc: Codeunit "QIX Custom Procedures";
                DepositEntryT: Record "QIX Deposit Entry";
            begin
                //CD4.0
                if "QIX Deposit" = true then begin
                    if "Document No." <> '' then begin
                        DepositEntryT.SetCurrentKey("Document No.", "Customer No.", "Sales Order No.");
                        DepositEntryT.SetRange("Customer No.", "Account No.");
                        DepositEntryT.SetRange("Document No.", "Document No.");
                        if Not DepositEntryT.IsEmpty() then
                            Error(CDText007, "Document No.");
                        if "Document No." <> xRec."Document No." then
                            EditDepositFromSO(Rec);
                    end else
                        EditDepositFromSO(Rec);
                end;

                //<QIX01.036CST>
                if lrecGenJournalTemplate.Get("Journal Template Name") then begin
                    if lrecGenJournalTemplate.Type = lrecGenJournalTemplate.Type::"Cash Receipts" then begin
                        "QIX Source Document No." := "Document No.";
                    end;
                    if lrecGenJournalTemplate.Type = lrecGenJournalTemplate.Type::Deposits then begin
                        "QIX Source Document No." := "External Document No.";
                    end;
                end;
                //</QIX01.036CST>
            end;
        }

        modify("Currency Code")
        {
            trigger OnBeforeValidate()
            begin
                //CD4.0
                if "Currency Code" <> xRec."Currency Code" then
                    EditDepositFromSO(Rec);
                //end CD4.0
            end;
        }

        modify(Amount)
        {
            trigger OnBeforeValidate()
            begin
                //CD4.0
                if Amount <> xRec.Amount then
                    EditDepositFromSO(Rec);
                //end CD4.0
            end;

            trigger OnAfterValidate()
            begin
                //CD4
                if (Amount <> xRec.Amount) and (xRec.Amount <> 0) then
                    Validate("QIX Deposit");
            end;
        }

        modify("Amount (LCY)")
        {
            trigger OnBeforeValidate()
            begin
                //CD4.0
                if "Amount (LCY)" <> xRec."Amount (LCY)" then
                    EditDepositFromSO(Rec);
                //end CD4.0
            end;

            trigger OnAfterValidate()
            begin
                //CD4
                if ("Amount (LCY)" <> xRec."Amount (LCY)") and (xRec."Amount (LCY)" <> 0) then
                    Validate("QIX Deposit");
            end;
        }


        modify("Applies-to Doc. No.")
        {
            trigger OnAfterValidate()
            begin
                //CD
                if "QIX Deposit" then
                    Error(CDText003 +
                          CDText004);
            end;
        }

        field(50000; "QIX Reference No."; Code[20])
        {
            Caption = 'Reference No.';
            Description = 'AXJST00006';
        }
        field(50100; "QIX Source Document No."; Code[35])
        {
            Caption = 'Source Document No.';
        }
        field(60100; "QIX Deposit on Order"; Boolean)
        {
            Caption = 'Deposit on Order';
            Description = 'CD';
        }
        field(60110; "QIX Deposit"; Boolean)
        {
            Caption = 'Deposit';
            Description = 'CD';

            trigger OnValidate()
            var
                FinancialManagementProc: Codeunit "QIX Custom Procedures";
            begin
                //CD4.0
                if "QIX Deposit" <> xRec."QIX Deposit" then begin
                    EditDepositFromSO(Rec);
                    if "QIX Deposit" = true then
                        xRecAmt := 0
                    else
                        xRecAmt := 2 * Amount;
                    UpdateDepositonSO(false, Rec, xRec, xRecAmt, xRecSONo);
                end else begin
                    xRecAmt := xRec.Amount;
                    UpdateDepositonSO(false, Rec, xRec, xRecAmt, xRecSONo);
                end;
                //end CD4.0

                //CD
                if "QIX Deposit" = true then begin
                    if "Document Type" <> "Document Type"::Payment then
                        Error(CDText006);

                    if ("Account No." <> '') and ("Account Type" <> "Account Type"::Customer) then
                        Error(CDText005);
                    //
                end;

                //CD4.0
                if "Document No." <> '' then
                    Validate("Document No.");
                //
            end;
        }
        field(60111; "QIX Sales Order No."; Code[20])
        {
            Caption = 'Sales Order No.';
            Description = 'CD37.02';
            Editable = true;
            TableRelation = "Sales Header"."No." WHERE("Document Type" = CONST(Order),
                                                        "Bill-to Customer No." = FIELD("Account No."));
            //This property is currently not supported
            //TestTableRelation = false;
            ValidateTableRelation = false;

            trigger OnValidate()
            var
                FinancialManagementProc: Codeunit "QIX Custom Procedures";
            begin
                //CD4
                xRecSONo := '';

                if "QIX Sales Order No." <> '' then
                    if "QIX Deposit" = false then
                        "QIX Deposit" := true;
                //...note... if "Sales Order No." = '' then it is still ok because it can be applied later
                /* this new code allows you to designate a Sales Order No. for multiple deposit situations
                  however the additional deposits will still have to be applied manually from the customer
                  ledger area. */

                //CD37.02
                if "QIX Sales Order No." <> '' then begin
                    if "QIX Sales Order No." <> xRec."QIX Sales Order No." then begin
                        if xRec."QIX Sales Order No." <> '' then begin
                            if ("QIX From Sales Order" = true) then
                                Error(CDText002);

                            //CD4
                            xRecSONo := xRec."QIX Sales Order No.";
                            UpdateDepositonSO(false, Rec, xRec, xRecAmt, xRecSONo);
                            DeleteDepositonSO(Rec, xRecSONo);

                        end else
                            UpdateDepositonSO(false, Rec, xRec, xRecAmt, xRecSONo);
                    end;

                end else begin
                    xRecSONo := xRec."QIX Sales Order No.";
                    if xRec."QIX Sales Order No." <> '' then
                        DeleteDepositonSO(Rec, xRecSONo);
                    UpdateDepositonSO(false, Rec, xRec, xRecAmt, xRecSONo);
                end;

            end;
        }
        field(60122; "QIX Deposit Correction"; Boolean)
        {
            Caption = 'Deposit Correction';
            Description = 'CD';
            Editable = false;
        }
        field(60123; "QIX GL Deposit Post"; Boolean)
        {
            Caption = 'GL Deposit Post';
            Description = 'CD';
        }
        field(60124; "QIX Applied Deposit Entry No."; Integer)
        {
            Caption = 'Applied Deposit Entry No.';
            Description = 'CD37.02';
            Editable = false;
        }
        field(60125; "QIX Apply-to Deposit Amount"; Decimal)
        {
            Caption = 'Apply-to Deposit Amount';
            Description = 'CD37.02';
        }
        field(60126; "QIX From Sales Order"; Boolean)
        {
            Caption = 'From Sales Order';
            Description = 'CD37.02';
            Editable = false;
        }
        field(60127; "QIX gblnCashReceipt"; Boolean)
        {
            Caption = 'gblnCashReceipt';
            Description = 'CD37.02';
            Editable = false;
        }
        field(60128; "QIX From NTN Bill Payment"; Boolean)
        {
            Caption = 'From NTN Bill Payment Card';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(60129; "QIX NTN Bill Payment No."; Code[20])
        {
            Caption = 'NTN Bill Payment No.';
            Editable = true;
            DataClassification = CustomerContent;
            TableRelation = "NTN Bill Payment Header"."No." WHERE("Customer No." = FIELD("Account No."));
            ValidateTableRelation = false;

            trigger OnValidate()
            var
                FinancialManagementProc: Codeunit "QIX Custom Procedures";
            begin
                xRecSONo := '';

                if "QIX NTN Bill Payment No." <> '' then
                    if "QIX Deposit" = false then
                        "QIX Deposit" := true;
                //...note... if  "QIX NTN Bill Payment No." = '' then it is still ok because it can be applied later
                /* this new code allows you to designate a Sales Order No. for multiple deposit situations
                  however the additional deposits will still have to be applied manually from the customer
                  ledger area. */

                if "QIX NTN Bill Payment No." <> '' then begin
                    if "QIX NTN Bill Payment No." <> xRec."QIX NTN Bill Payment No." then begin
                        if xRec."QIX NTN Bill Payment No." <> '' then begin
                            if ("QIX From NTN Bill Payment" = true) then
                                Error(CDText009);

                            xNTNBillPaymentNo := xRec."QIX NTN Bill Payment No.";
                            UpdateDepositonNTNBillPaymentNo(false, Rec, xRec, xRecAmt, xNTNBillPaymentNo);
                            DeleteDepositonNTNBillPayment(Rec, xNTNBillPaymentNo);
                        end else
                            UpdateDepositonNTNBillPaymentNo(false, Rec, xRec, xRecAmt, xNTNBillPaymentNo);
                    end;
                end else begin
                    xNTNBillPaymentNo := xRec."QIX NTN Bill Payment No.";
                    if xRec."QIX NTN Bill Payment No." <> '' then
                        DeleteDepositonNTNBillPayment(Rec, xNTNBillPaymentNo);
                    UpdateDepositonNTNBillPaymentNo(false, Rec, xRec, xRecAmt, xNTNBillPaymentNo);
                end;
            end;
        }
    }
    trigger OnDelete()
    begin
        //CD37.02
        if "QIX Deposit" then begin
            if "QIX Sales Order No." <> '' then
                DeleteDepositonSO(Rec, xRecSONo);
            IF "QIX NTN Bill Payment No." <> '' then
                DeleteDepositonNTNBillPayment(Rec, Rec."QIX NTN Bill Payment No.");
        end;
    end;

    trigger OnModify()
    begin
        //CD 37.02
        if "QIX From Sales Order" = true then
            Error(CDText002);
    end;

    procedure EditDepositFromSO(var Rec_Var: Record "Gen. Journal Line")
    var
        CDText008: Label 'You cannot edit this field because this entry came from a sales order.';
    begin
        with Rec_Var do begin
            //CD
            if "QIX From Sales Order" = true then
                Error(CDText008);
        end;
    end;

    procedure DeleteDepositonSO(var Rec_Var: Record "Gen. Journal Line"; xRecSONo: Code[20])
    var
        CDText000: Label 'You will be deleting the deposit entry on Sales Order No. %1.  Do you want to continue?';
        CDText001: Label 'Delete Journal line has been stopped.';
        TotalUnpostedDeposit: Decimal;
        xRecTotalUnpostedDeposit: Decimal;
        DepositSetupT: Record "QIX Deposit Setup";
        SalesHeaderT: Record "Sales Header";
        SalesHeaderT2: Record "Sales Header";
        lvGenJnlLine: Record "Gen. Journal Line";
        lvGenJnlLine2: Record "Gen. Journal Line";
    begin
        //CD   {DeleteDepositonSO}
        //CD4
        with Rec_Var do begin
            if xRecSONo = '' then
                xRecSONo := "QIX Sales Order No.";
            //cd4
            if SalesHeaderT.Get(SalesHeaderT."Document Type"::Order, xRecSONo) then
                if SalesHeaderT."QIX Deposit Entry No." = 0 then
                    if "QIX From Sales Order" then begin     //CD4
                        if not Confirm(CDText000, false, "QIX Sales Order No.") then
                            Error(CDText001)
                        else begin
                            SalesHeaderT."QIX Deposit Amount Applied" := 0;
                            SalesHeaderT."QIX Deposit Entry" := false;
                            SalesHeaderT."QIX Deposit Entry Doc. No." := '';
                            SalesHeaderT."QIX Deposit Entry Amount" := 0;
                            SalesHeaderT."QIX Deposit Entry Posted" := false;
                            SalesHeaderT."QIX Deposit Jnl Line No." := 0;
                            //CD4
                            TotalUnpostedDeposit := 0;
                            if DepositSetupT.Get() then begin
                                //lvGenJnlLine.SETFILTER(lvGenJnlLine."Journal Template Name",DepositSetupT."Journal Template Name");
                                lvGenJnlLine.SetFilter("Account No.", SalesHeaderT."Bill-to Customer No.");
                                lvGenJnlLine.SetFilter("QIX Deposit", '%1', true);
                                lvGenJnlLine.SetFilter("QIX Sales Order No.", SalesHeaderT."No.");
                                lvGenJnlLine.SetFilter("Line No.", '<>%1', "Line No.");
                                if lvGenJnlLine.Find('-') then
                                    repeat
                                        TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                                    until lvGenJnlLine.Next = 0;
                            end;

                            TotalUnpostedDeposit := TotalUnpostedDeposit - Amount;
                            //SalesHeaderT."Deposits Unposted" := TotalUnpostedDeposit; //v4
                            //SalesHeaderT.CALCFIELDS("Deposits Posted");  v4
                            //SalesHeaderT."Total Deposits" := TotalUnpostedDeposit + SalesHeaderT."Posted Deposits";
                            //end CD4

                            SalesHeaderT.Modify;
                        end;

                    end else begin     /*-not from SO but still need to update-*/
                                       //CD4
                        TotalUnpostedDeposit := 0;
                        if DepositSetupT.Get() then begin
                            //lvGenJnlLine.SETFILTER(lvGenJnlLine."Journal Template Name",DepositSetupT."Journal Template Name");
                            lvGenJnlLine.SetFilter("Account No.", SalesHeaderT."Bill-to Customer No.");
                            lvGenJnlLine.SetFilter("QIX Deposit", '%1', true);
                            lvGenJnlLine.SetFilter("QIX Sales Order No.", SalesHeaderT."No.");
                            lvGenJnlLine.SetFilter("Line No.", '<>%1', "Line No.");
                            if lvGenJnlLine.Find('-') then
                                repeat
                                    TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                                until lvGenJnlLine.Next = 0;
                        end;
                        //MESSAGE('Amt is %1',TotalUnpostedDeposit);
                        //TotalUnpostedDeposit := TotalUnpostedDeposit - Amount;
                        //SalesHeaderT."Deposits Unposted" := TotalUnpostedDeposit;  v4
                        //SalesHeaderT.CALCFIELDS("Deposits Posted");                v4
                        //SalesHeaderT."Total Deposits" := TotalUnpostedDeposit + SalesHeaderT."Posted Deposits";
                        //end CD4

                        SalesHeaderT.Modify;

                    end;
        end;

    end;

    procedure UpdateDepositonSO(FromLookup: Boolean; var Rec_Var: Record "Gen. Journal Line"; xRec: Record "Gen. Journal Line"; xRecAmt: Decimal; xRecSONo: Code[20])
    var
        TotalUnpostedDeposit: Decimal;
        xRecTotalUnpostedDeposit: Decimal;
        DepositSetupT: Record "QIX Deposit Setup";
        lvGenJnlLine: Record "Gen. Journal Line";
        lvGenJnlLine2: Record "Gen. Journal Line";
        SalesHeaderT: Record "Sales Header";
        SalesHeaderT2: Record "Sales Header";
    begin
        with Rec_Var do begin
            //CD4
            //CD37.03
            TotalUnpostedDeposit := 0;
            xRecTotalUnpostedDeposit := 0;
            if "QIX Sales Order No." <> '' then begin
                if SalesHeaderT.Get(SalesHeaderT."Document Type"::Order, "QIX Sales Order No.") then begin
                    if DepositSetupT.Get() then begin
                        lvGenJnlLine.SetFilter(lvGenJnlLine."Journal Template Name", DepositSetupT."Journal Template Name");
                        //lvGenJnlLine.SETFILTER("Account No.",SalesHeaderT."Bill-to Customer No.");
                        lvGenJnlLine.SetFilter("QIX Deposit", '%1', true);
                        lvGenJnlLine.SetFilter("QIX Sales Order No.", SalesHeaderT."No.");
                        if lvGenJnlLine.Find('-') then
                            repeat
                                TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                            until lvGenJnlLine.Next = 0;
                    end;
                    if FromLookup = false then
                        TotalUnpostedDeposit := TotalUnpostedDeposit + Amount - xRecAmt
                    else
                        TotalUnpostedDeposit := TotalUnpostedDeposit;
                    //SalesHeaderT."Deposits Unposted" := TotalUnpostedDeposit;   //v4
                    //SalesHeaderT.CALCFIELDS("Posted Deposits");                 //v4
                    //SalesHeaderT."Total Deposits" := TotalUnpostedDeposit + SalesHeaderT."Posted Deposits";
                    SalesHeaderT.Modify;
                end;

                if (xRec."QIX Sales Order No." <> '') and
                   (xRec."QIX Sales Order No." <> "QIX Sales Order No.") then
                    if SalesHeaderT2.Get(SalesHeaderT2."Document Type"::Order, xRec."QIX Sales Order No.") then begin
                        if DepositSetupT.Get() then begin
                            lvGenJnlLine2.SetFilter("Journal Template Name", DepositSetupT."Journal Template Name");
                            lvGenJnlLine2.SetFilter("Journal Batch Name", DepositSetupT."Journal Batch Name");
                            //lvGenJnlLine2.SETFILTER("Account No.",SalesHeaderT2."Bill-to Customer No.");
                            lvGenJnlLine2.SetFilter("QIX Deposit", '%1', true);
                            lvGenJnlLine2.SetFilter("QIX Sales Order No.", xRecSONo);
                            if lvGenJnlLine2.Find('-') then
                                repeat
                                    xRecTotalUnpostedDeposit := xRecTotalUnpostedDeposit + lvGenJnlLine2.Amount;
                                until lvGenJnlLine2.Next = 0;
                        end;
                        xRecTotalUnpostedDeposit := xRecTotalUnpostedDeposit - Amount;   /*-less the current rec amt-*/
                                                                                         //SalesHeaderT2."Deposits Unposted" := xRecTotalUnpostedDeposit;  //v4
                                                                                         //SalesHeaderT2.CALCFIELDS("Posted Deposits");                    //4
                                                                                         //SalesHeaderT2."Total Deposits" := xRecTotalUnpostedDeposit + SalesHeaderT2."Posted Deposits";
                        SalesHeaderT2.Modify;
                    end;

            end else begin
                xRecSONo := xRec."QIX Sales Order No.";
                if SalesHeaderT.Get(SalesHeaderT."Document Type"::Order, xRecSONo) then begin
                    if DepositSetupT.Get() then begin
                        lvGenJnlLine.SetFilter(lvGenJnlLine."Journal Template Name", DepositSetupT."Journal Template Name");
                        //lvGenJnlLine.SETFILTER("Account No.",SalesHeaderT."Bill-to Customer No.");
                        lvGenJnlLine.SetFilter("QIX Deposit", '%1', true);
                        lvGenJnlLine.SetFilter("QIX Sales Order No.", SalesHeaderT."No.");
                        if lvGenJnlLine.Find('-') then
                            repeat
                                TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                            until lvGenJnlLine.Next = 0;
                    end;
                    //TotalUnpostedDeposit := TotalUnpostedDeposit - Amount; {-less the line that I am on-}
                    //SalesHeaderT."Deposits Unposted" := TotalUnpostedDeposit;   //v4
                    //SalesHeaderT.CALCFIELDS("Posted Deposits");                 //4
                    //SalesHeaderT."Total Deposits" := TotalUnpostedDeposit + SalesHeaderT."Posted Deposits";
                    SalesHeaderT.Modify;
                end;
            end;
        end;
    end;

    procedure DeleteDepositonNTNBillPayment(var Rec_Var: Record "Gen. Journal Line"; xNTBillPaymentNo: Code[20])
    var
        DepositSetupT: Record "QIX Deposit Setup";
        NTNBillPayment: Record "NTN Bill Payment Header";
        NTNBillPayment2: Record "NTN Bill Payment Header";
        lvGenJnlLine: Record "Gen. Journal Line";
        lvGenJnlLine2: Record "Gen. Journal Line";
        TotalUnpostedDeposit: Decimal;
        xRecTotalUnpostedDeposit: Decimal;
        CDText000: Label 'You will be deleting the deposit entry on Sales Order No. %1.  Do you want to continue?';
        CDText001: Label 'Delete Journal line has been stopped.';
    begin
        if xNTBillPaymentNo = '' then
            xNTBillPaymentNo := Rec_Var."QIX NTN Bill Payment No.";
        if NTNBillPayment.Get(xNTBillPaymentNo) then
            if NTNBillPayment."QIX Deposit No." = '' then
                if Rec_Var."QIX From NTN Bill Payment" then begin     //CD4
                    if not Confirm(CDText000, false, Rec_Var."QIX NTN Bill Payment No.") then
                        Error(CDText001)
                    else begin
                        NTNBillPayment."QIX Deposit No." := '';
                        NTNBillPayment."QIX Deposit Entry" := false;
                        NTNBillPayment."QIX Posted Deposit" := false;
                        NTNBillPayment."QIX Posted Deposit No." := '';
                        NTNBillPayment."QIX Deposit Amount" := 0;
                        NTNBillPayment."QIX Deposit Jnl Line No." := 0;
                        TotalUnpostedDeposit := 0;
                        if DepositSetupT.Get() then begin
                            lvGenJnlLine.SetFilter("Account No.", NTNBillPayment."Customer No.");
                            lvGenJnlLine.SetRange("QIX Deposit", true);
                            lvGenJnlLine.SetFilter("QIX NTN Bill Payment No.", NTNBillPayment."No.");
                            lvGenJnlLine.SetFilter("Line No.", '<>%1', "Line No.");
                            if lvGenJnlLine.FindFirst() then
                                repeat
                                    TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                                until lvGenJnlLine.Next = 0;
                        end;
                        TotalUnpostedDeposit := TotalUnpostedDeposit - Amount;
                        NTNBillPayment.Modify;
                    end;
                end else begin
                    TotalUnpostedDeposit := 0;
                    if DepositSetupT.Get() then begin
                        lvGenJnlLine.SetRange("Account No.", NTNBillPayment."Customer No.");
                        lvGenJnlLine.SetRange("QIX Deposit", true);
                        lvGenJnlLine.SetRange("QIX NTN Bill Payment No.", NTNBillPayment."No.");
                        lvGenJnlLine.SetFilter("Line No.", '<>%1', "Line No.");
                        if lvGenJnlLine.FindFirst() then
                            repeat
                                TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                            until lvGenJnlLine.Next = 0;
                    end;
                    NTNBillPayment.Modify;
                end;
    end;

    procedure UpdateDepositonNTNBillPaymentNo(FromLookup: Boolean; var Rec_Var: Record "Gen. Journal Line"; xRec: Record "Gen. Journal Line"; xRecAmt: Decimal; xRecNTNBillPaymentNo: Code[20])
    var
        TotalUnpostedDeposit: Decimal;
        xRecTotalUnpostedDeposit: Decimal;
        DepositSetupT: Record "QIX Deposit Setup";
        lvGenJnlLine: Record "Gen. Journal Line";
        lvGenJnlLine2: Record "Gen. Journal Line";
        NTNBillPaymentHeader: Record "NTN Bill Payment Header";
        NTNBillPaymentHeader2: Record "NTN Bill Payment Header";
    begin
        TotalUnpostedDeposit := 0;
        xRecTotalUnpostedDeposit := 0;
        if Rec_Var."QIX NTN Bill Payment No." <> '' then begin
            if NTNBillPaymentHeader.Get(Rec_Var."QIX NTN Bill Payment No.") then begin
                if DepositSetupT.Get() then begin
                    lvGenJnlLine.SetFilter("Journal Template Name", DepositSetupT."Journal Template Name");
                    lvGenJnlLine.SetFilter("Journal Batch Name", DepositSetupT."Journal Batch Name");
                    lvGenJnlLine.SetRange("QIX Deposit", true);
                    lvGenJnlLine.SetRange("QIX NTN Bill Payment No.", NTNBillPaymentHeader."No.");
                    if lvGenJnlLine.FindFirst() then
                        repeat
                            TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                        until lvGenJnlLine.Next = 0;
                end;
                if FromLookup = false then
                    TotalUnpostedDeposit := TotalUnpostedDeposit + Amount - xRecAmt
                else
                    TotalUnpostedDeposit := TotalUnpostedDeposit;
                NTNBillPaymentHeader.Modify;
            end;

            if (xRec."QIX NTN Bill Payment No." <> '') and
               (xRec."QIX NTN Bill Payment No." <> "QIX NTN Bill Payment No.") then
                if NTNBillPaymentHeader2.Get(xRec."QIX NTN Bill Payment No.") then begin
                    if DepositSetupT.Get() then begin
                        lvGenJnlLine2.SetFilter("Journal Template Name", DepositSetupT."Journal Template Name");
                        lvGenJnlLine2.SetRange("Journal Batch Name", DepositSetupT."Journal Batch Name");
                        lvGenJnlLine2.SetRange("QIX Deposit", true);
                        lvGenJnlLine2.SetRange("QIX NTN Bill Payment No.", NTNBillPaymentHeader."No.");
                        if lvGenJnlLine2.FindFirst() then
                            repeat
                                xRecTotalUnpostedDeposit := xRecTotalUnpostedDeposit + lvGenJnlLine2.Amount;
                            until lvGenJnlLine2.Next = 0;
                    end;
                    xRecTotalUnpostedDeposit := xRecTotalUnpostedDeposit - Amount;
                    NTNBillPaymentHeader2.Modify;
                end;

        end else begin
            xNTNBillPaymentNo := xRec."QIX NTN Bill Payment No.";
            if NTNBillPaymentHeader.Get(xNTNBillPaymentNo) then begin
                if DepositSetupT.Get() then begin
                    lvGenJnlLine.SetFilter("Journal Template Name", DepositSetupT."Journal Template Name");
                    lvGenJnlLine.SetRange("Journal Batch Name", DepositSetupT."Journal Batch Name");
                    lvGenJnlLine.SetFilter("QIX Deposit", '%1', true);
                    lvGenJnlLine.SetFilter("QIX NTN Bill Payment No.", NTNBillPaymentHeader."No.");
                    if lvGenJnlLine.FindFirst() then
                        repeat
                            TotalUnpostedDeposit := TotalUnpostedDeposit + lvGenJnlLine.Amount;
                        until lvGenJnlLine.Next = 0;
                end;
                NTNBillPaymentHeader.Modify;
            end;
        end;
    end;

    procedure SetgblnCashReceipt(pblnCashReceipt: Boolean)
    begin
        //gblnCashReceipt := pblnCashReceipt;
        "QIX gblnCashReceipt" := pblnCashReceipt;
    end;

    procedure GetgblnCashReceipt(): Boolean
    begin
        exit("QIX gblnCashReceipt");
    end;

    var
        CDText000: Label 'You will be deleting the deposit entry on Sales Order No. %1.  Do you want to continue?';
        CDText001: Label 'Delete Journal line has been stopped.';
        CDText002: Label 'You can not edit a deposit that came from a sales order.  ';
        CDText003: Label 'You do not apply deposits here. \';
        CDText004: Label 'Deposits are applied on Sales Orders.';
        CDText005: Label 'Deposits are only used with Account type of Customer.';
        CDText006: Label 'Deposit is only valid for Payments.';
        CDText009: Label 'You can not edit a deposit that came from NTN Bill Payment.';
        xRecSONo: Code[20];
        xNTNBillPaymentNo: Code[20];
        xRecAmt: Decimal;
        CDText007: Label 'Document No. %1 already exists in the Deposit Entry table.';
        CDText008: Label 'You cannot edit this field because this entry came from a sales order.';
        gblnCashReceipt: Boolean;
}

