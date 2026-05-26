codeunit 70002 "QIX CustEntry-Apply Post. Dep."
{
    // //CD    Copy of CU 226 "CustEntry-Apply Posted Entries"
    //         Add 14 Global variables
    //         Add 2 text constants
    //         Add Code below
    //         Add permissions to modify the cust. ledger entry table
    // //CD37.02  Added Code to populate the new field Applied Deposit Entry No.
    // //CD37.03  Removed the line looking to the Cust. Ledger for the "Bal. Account No."
    //                The "Bal. Account No." needs to be blank.
    // 
    // QIX01.01.01 27/05/2015 1CF_RPA Upgraded and redesigned to NAV2015
    //                            Added "Dimension Set ID"

    Permissions = TableData "Cust. Ledger Entry" = rimd,
                  TableData "Vendor Ledger Entry" = rimd,
                  TableData "Sales Invoice Header" = rm;
    TableNo = "Cust. Ledger Entry";

    trigger OnRun()
    var
        EntriesToApply: Record "Cust. Ledger Entry";
        ApplicationDate: Date;
        AdjustedAmtApplied: Decimal;
        CurrentRec: Record "Cust. Ledger Entry";
        CustLT: Record "Cust. Ledger Entry";
    begin
        with Rec do begin
            if not PaymentToleracenMgt.PmtTolCust(Rec) then
                exit;
            ApplicationDate := 0D;
            EntriesToApply.SetCurrentKey("Customer No.", "Applies-to ID");
            EntriesToApply.SetRange("Customer No.", "Customer No.");
            EntriesToApply.SetRange("Applies-to ID", "Applies-to ID");
            EntriesToApply.Find('-');
            repeat
                if EntriesToApply."Posting Date" > ApplicationDate then
                    ApplicationDate := EntriesToApply."Posting Date";
            until EntriesToApply.Next = 0;
            PostApplication.SetValues("Document No.", ApplicationDate);
            PostApplication.LookupMode(true);
            if ACTION::LookupOK = PostApplication.RunModal then begin
                GenJnlLine.Init;
                PostApplication.GetValues(GenJnlLine."Document No.", GenJnlLine."Posting Date");
                //CD
                PostingDate := GenJnlLine."Posting Date";
                DocNo := GenJnlLine."Document No.";
                AdjustedAmtApplied := "QIX Apply-to Deposit Amount";
                //end CD
                if GenJnlLine."Posting Date" < ApplicationDate then
                    Error(
                      Text003,
                      GenJnlLine.FieldCaption("Posting Date"), FieldCaption("Posting Date"), TableCaption);
            end else
                exit;

            Window.Open(Text001);

            //CD
            // Post Deposit as Payment
            DepositSetupT.Get;
            DepositEntryT.Get("QIX Apply-to Deposit Entry No.");
            GenJnlLine."Posting Date" := PostingDate;  //Set in PostApplication.GetValues above
            GenJnlLine."Document No." := DocNo;        //Set in PostApplication.GetValues above
            GenJnlLine."Document Date" := GenJnlLine."Posting Date";
            GenJnlLine.Description := 'Deposit Doc #' + DepositEntryT."Document No.";
            GenJnlLine."Shortcut Dimension 1 Code" := "Global Dimension 1 Code";
            GenJnlLine."Shortcut Dimension 2 Code" := "Global Dimension 2 Code";
            //>> QIX01.01.01_RPA Start
            GenJnlLine."Dimension Set ID" := "Dimension Set ID";
            //<< QIX01.01.01_RPA End
            GenJnlLine."Reason Code" := "Reason Code";
            GenJnlLine."Account Type" := GenJnlLine."Account Type"::Customer;
            GenJnlLine."Account No." := "Customer No.";
            GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
            GenJnlLine."QIX Deposit" := true;
            //ledger Invoice No.
            GenJnlLine."External Document No." := "External Document No.";
            GenJnlLine."Currency Code" := "Currency Code";
            GenJnlLine.Amount := "QIX Apply-to Deposit Amount";
            GenJnlLine."Amount (LCY)" := Round("QIX Apply-to Deposit Amount");
            GenJnlLine."Currency Factor" := 1;
            GenJnlLine."Bill-to/Pay-to No." := "Sell-to Customer No.";
            GenJnlLine."Salespers./Purch. Code" := "Salesperson Code";
            GenJnlLine."System-Created Entry" := true;
            GenJnlLine."On Hold" := "On Hold";
            GenJnlLine."Applies-to Doc. Type" := "Document Type";
            //GenJnlLine."Applies-to Doc. No." := DocNo;
            GenJnlLine."Applies-to Doc. No." := "Document No.";
            GenJnlLine."Allow Application" := "Bal. Account No." = '';
            GenJnlLine."Due Date" := "Due Date";
            GenJnlLine."Source Type" := GenJnlLine."Source Type"::Customer;
            GenJnlLine."Source No." := "Customer No.";
            GenJnlLine."Source Code" := DepositSetupT."Ledger Application Source Code";
            //CD37.02
            GenJnlLine."QIX Applied Deposit Entry No." := "QIX Apply-to Deposit Entry No.";
            GenJnlLine."QIX Apply-to Deposit Amount" := "QIX Apply-to Deposit Amount";

            //>> QIX01.01.01_RPA Start
            //LedgEntryDim.RESET;
            //LedgEntryDim.SETRANGE("Table ID",DATABASE::"Cust. Ledger Entry");
            //LedgEntryDim.SETRANGE("Entry No.","Entry No.");
            //TempJnlLineDim.RESET;
            //TempJnlLineDim.DELETEALL;
            //DimMgt.CopyLedgEntryDimToJnlLineDim(LedgEntryDim,TempJnlLineDim);

            //GenJnlPostLine.RunWithCheck(GenJnlLine,TempJnlLineDim);
            GenJnlPostLine.RunWithCheck(GenJnlLine);
            //<< QIX01.01.01_RPA End

            // Post Deposit similar to Balance Account
            CustLedgEntry2.Find('+');
            //CustPostingGr.GET("Customer Posting Group");
            GenJnlLine.Init;
            GenJnlLine."Posting Date" := PostingDate;
            GenJnlLine."Document Date" := GenJnlLine."Posting Date";
            GenJnlLine.Description := 'Deposit Doc #' + DepositEntryT."Document No.";
            //CD37.02
            GenJnlLine."QIX Applied Deposit Entry No." := DepositEntryT."Entry No.";
            GenJnlLine."QIX Apply-to Deposit Amount" := "QIX Apply-to Deposit Amount";
            //
            GenJnlLine."Shortcut Dimension 1 Code" := "Global Dimension 1 Code";
            GenJnlLine."Shortcut Dimension 2 Code" := "Global Dimension 2 Code";
            //>> QIX01.01.01_RPA Start
            GenJnlLine."Dimension Set ID" := "Dimension Set ID";
            //<< QIX01.01.01_RPA End
            GenJnlLine."Reason Code" := "Reason Code";
            GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
            GenJnlLine."Account No." := DepositEntryT."Deposit Account No.";       //
            GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
            GenJnlLine."QIX Deposit" := true;
            GenJnlLine."Document No." := DocNo;
            GenJnlLine."External Document No." := "External Document No.";
            GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"Bank Account";
            //GenJnlLine."Bal. Account No." := "Bal. Account No.";    //CD37.03<---- removed
            GenJnlLine."Bal. Account No." := '';                      //CD37.03<---- replaced
            GenJnlLine."Currency Code" := "Currency Code";
            GenJnlLine.Amount := -"QIX Apply-to Deposit Amount";
            GenJnlLine."Amount (LCY)" :=
             -Round("QIX Apply-to Deposit Amount");
            GenJnlLine."Currency Factor" := 1;
            GenJnlLine."Applies-to Doc. Type" := "Document Type";
            GenJnlLine."Applies-to Doc. No." := DocNo;
            GenJnlLine."Source Type" := GenJnlLine."Source Type"::Customer;
            GenJnlLine."Source No." := "Customer No.";
            GenJnlLine."Source Code" := DepositSetupT."Ledger Application Source Code";

            //>> QIX01.01.01_RPA Start
            //GenJnlPostLine.RunWithCheck(GenJnlLine,TempJnlLineDim);
            GenJnlPostLine.RunWithCheck(GenJnlLine);
            //<< QIX01.01.01_RPA End

            CurrentRec.Reset;
            CurrentRec.Get("Entry No.");
            CurrentRec.CalcFields("Remaining Amt. (LCY)");
            if CurrentRec."Remaining Amt. (LCY)" = 0 then
                Open := false;

            //  Post the deposit information.
            DepJnlLine.Init;
            DepJnlLine."Deposit Entry No." := "QIX Apply-to Deposit Entry No.";
            DepJnlLine."Deposit Amount" := "QIX Apply-to Deposit Amount";
            DepJnlLine."Sales Order No." := '';
            DepJnlLine."G/L Account" := DepositEntryT."Deposit Account No.";    //
            DepJnlLine."Customer Posting Group" := "Customer Posting Group";
            DepJnlLine."Posting Date" := PostingDate;
            DepJnlLine."Document No." := DocNo;
            DepJnlLine."Source Code" := DepositSetupT."Ledger Application Source Code";
            DepJnlLine."Shortcut Dimension 1 Code" := "Global Dimension 1 Code";
            DepJnlLine."Shortcut Dimension 2 Code" := "Global Dimension 2 Code";
            //>> QIX01.01.01_RPA Start
            DepJnlLine."Dimension Set ID" := "Dimension Set ID";
            //<< QIX01.01.01_RPA End

            DepJnlPostLine.Run(DepJnlLine);

            //Put deposit info on Posted Invoice
            if "QIX Update Posted Invoice" = true then
                if SalesInvHeaderT.Get(DocNo) then begin
                    if SalesInvHeaderT."QIX Deposit Entry No." <> 0 then begin   //edit info.
                        SalesInvHeaderT."QIX Deposit Entry No." := 0;
                        SalesInvHeaderT."QIX Multiple Deposits" := true;
                        SalesInvHeaderT."QIX Deposit Document No." := '';
                        SalesInvHeaderT."QIX Deposit Posting Date" := PostingDate;
                        SalesInvHeaderT."QIX Deposit Amount Applied" := SalesInvHeaderT."QIX Deposit Amount Applied" +
                                                                    AdjustedAmtApplied;
                        SalesInvHeaderT.Modify;
                    end else
                        if SalesInvHeaderT."QIX Multiple Deposits" = true then begin   //edit info.
                            SalesInvHeaderT."QIX Deposit Amount Applied" := SalesInvHeaderT."QIX Deposit Amount Applied" +
                                                                        AdjustedAmtApplied;
                            SalesInvHeaderT."QIX Deposit Posting Date" := PostingDate;
                            SalesInvHeaderT.Modify;
                        end else begin                                         //insert info.
                            SalesInvHeaderT."QIX Deposit Entry No." := "QIX Apply-to Deposit Entry No.";
                            SalesInvHeaderT."QIX Deposit Amount Applied" := AdjustedAmtApplied;
                            SalesInvHeaderT."QIX Deposit Posting Date" := PostingDate;
                            SalesInvHeaderT."QIX Deposit Document No." := DepositEntryT."Document No.";
                            SalesInvHeaderT.Modify;
                        end;
                end;

            //Update Deposit
            if DepositEntryT."Remaining Amount" > "QIX Apply-to Deposit Amount" then
                Error(CDText000, "Document No.");
            DepositEntryT."Remaining Amount" := DepositEntryT."Remaining Amount" - "QIX Apply-to Deposit Amount";
            if DepositEntryT."Remaining Amount" = 0 then
                DepositEntryT.Closed := true;
            if DepositEntryT."Remaining Amount" < 0 then
                DepositEntryT.Closed := false;
            DepositEntryT.Modify;

            //clear deposit fields on Cust. ledger
            CustLT.Reset;
            if CustLT.Get("Entry No.") then begin
                if not CustLT.Open then begin
                    CurrentRec.Reset;
                    if CurrentRec.Find('+') then   //last
                        CustLT."Closed by Entry No." := CurrentRec."Entry No."
                    else
                        CustLT."Closed by Entry No." := DepositEntryT."Entry No.";
                    CustLT."Closed at Date" := PostingDate;
                    CustLT."Closed by Amount" := AdjustedAmtApplied;
                    CustLT."Closed by Amount (LCY)" := AdjustedAmtApplied;
                    CustLT."Closed by Currency Code" := DepositEntryT."Currency Code";
                    CustLT."Closed by Currency Amount" := AdjustedAmtApplied;
                end;

                CustLT."QIX Apply-to Deposit Entry No." := 0;
                CustLT."QIX Apply-to Deposit Amount" := 0;
                CustLT."QIX Update Posted Invoice" := false;
                CustLT.Modify;
            end;

            //CD end

            Commit;
            Window.Close;
            Message(Text002);
        end;
    end;

    var
        Text001: Label 'Posting application...';
        Text002: Label 'The application was successfully posted.';
        Text003: Label 'The %1 entered must not be before the %2 on the %3.';
        Text004: Label 'The application was successfully posted though no entries have been applied.';
        SourceCodeSetup: Record "Source Code Setup";
        GenJnlLine: Record "Gen. Journal Line";
        PostApplication: Page "Post Application";
        GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        PaymentToleracenMgt: Codeunit "Payment Tolerance Management";
        Window: Dialog;
        EntryNoBeforeApplication: Integer;
        EntryNoAfterApplication: Integer;
        DepositSetupT: Record "QIX Deposit Setup";
        DepositEntryT: Record "QIX Deposit Entry";
        CustPostingGr: Record "Customer Posting Group";
        CustLedgEntry2: Record "Cust. Ledger Entry";
        GenJnlLine2: Record "Gen. Journal Line";
        DepJnlLine: Record "QIX Deposit Journal Line";
        DepJnlPostLine: Codeunit "QIX Deposit Jnl.-Post Line";
        DimMgt: Codeunit DimensionManagement;
        GenJnlCheckLine: Codeunit "Gen. Jnl.-Check Line";
        LedgCount: Integer;
        PostingDate: Date;
        DocNo: Code[20];
        SalesInvHeaderT: Record "Sales Invoice Header";
        CDText000: Label 'The remaining amount on deposit %1 is not enough.';
        CDText001: Label 'The process has been temporarily interupted. Please try the post application again.';

    local procedure FindLastApplDtldCustLedgEntry(): Integer
    var
        DtldCustLedgEntry: Record "Detailed Cust. Ledg. Entry";
    begin
        DtldCustLedgEntry.LockTable;
        if DtldCustLedgEntry.Find('+') then
            exit(DtldCustLedgEntry."Entry No.")
        else
            exit(0);
    end;
}

