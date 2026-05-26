codeunit 70000 "QIX Deposit Jnl.-Post Line"
{
    // //CD37.02  Added local function related to controling what is editable on the Deposit ledger
    // 
    // QIX01.01.01 27/05/2015 1CF_RPA Upgrade to NAV2015
    //                            Deleted func. "CopyDocDimToLedgLineDim"
    //                            Added "Dimension Set ID"

    Permissions = TableData "QIX Deposit Entry" = im;
    TableNo = "QIX Deposit Journal Line";

    trigger OnRun()
    begin
        DepJnlLine.Copy(Rec);
        Code();
        Rec := DepJnlLine;
    end;

    var
        DepositDetailT: Record "QIX Deposit Detail Entry";
        NextEntryNo: Integer;
        DepJnlLine: Record "QIX Deposit Journal Line";
        CDText000: Label 'You must post the deposit in the cash receipts journal before posting this order.';
        CDText001: Label 'The deposit has closed since you applied it.  Remove the deposit or select a another one.';
        CDText002: Label 'You can not apply more then $ %1 which is remaining on the deposit.';
        CDText003: Label 'Deposit Entry No. %1 does not exist.';
        CDText004: Label 'The Outstanding amount ($) on Correcting Deposit Orders must be the positive equal of the Deposit Applied amount.';
        DepositEntryT: Record "QIX Deposit Entry";
        DepositSetupT: Record "QIX Deposit Setup";
        GenJnlLine: Record "Gen. Journal Line";
        CDTest006: Label 'Posting is stopped because there are unposted deposit payments for this Sales Order.';

    procedure "Code"()
    begin
        with DepJnlLine do begin

            if NextEntryNo = 0 then begin
                DepositDetailT.LockTable;
                if DepositDetailT.Find('+') then
                    NextEntryNo := DepositDetailT."Entry No.";
                NextEntryNo := NextEntryNo + 1;
            end;

            DepositDetailT."Deposit Entry No." := "Deposit Entry No.";
            DepositDetailT."Posting Date" := "Posting Date";
            DepositDetailT."Document No." := "Document No.";
            DepositDetailT."Customer Posting Group" := "Customer Posting Group";
            DepositDetailT."Currency Code" := "Currency Code";
            DepositDetailT."Deposit Amount" := "Deposit Amount";
            DepositDetailT."G/L Account" := "G/L Account";
            DepositDetailT."Source Code" := "Source Code";
            DepositDetailT."Batch Name" := "Journal Batch Name";
            DepositDetailT."Reason Code" := "Reason Code";
            DepositDetailT."Entry No." := NextEntryNo;
            DepositDetailT."User ID" := UserId;
            DepositDetailT."Shortcut Dimension 1 Code" := "Shortcut Dimension 1 Code";
            DepositDetailT."Shortcut Dimension 2 Code" := "Shortcut Dimension 2 Code";
            //>> QIX01.01.01_RPA Start
            DepositDetailT."Dimension Set ID" := "Dimension Set ID";
            //<< QIX01.01.01_RPA End
            DepositDetailT."Deposit Correction" := "Deposit Correction";
            DepositDetailT.Insert;
            NextEntryNo := NextEntryNo + 1;

        end;
    end;

    procedure TestSODepositPost(SalesHeaderT: Record "Sales Header")
    var
        DepositEntryT: Record "QIX Deposit Entry";
    begin
        if (SalesHeaderT."QIX Deposit Jnl Line No." <> 0) and
           (SalesHeaderT."QIX Deposit Entry Posted" = false) then
            Error(CDText000);

        //CD37.02
        if DepositSetupT.Get() then begin
            GenJnlLine.SetFilter(GenJnlLine."Journal Template Name", DepositSetupT."Journal Template Name");
            //GenJnlLine.SETFILTER(GenJnlLine."Journal Batch Name",DepositSetupT."Journal Batch Name");
            GenJnlLine.SetFilter(GenJnlLine."QIX Sales Order No.", SalesHeaderT."No.");
            if GenJnlLine.Find('-') then
                Error(CDTest006);
        end;

        if SalesHeaderT."QIX Deposit Entry No." <> 0 then
            if DepositEntryT.Get(SalesHeaderT."QIX Deposit Entry No.") then begin
                if DepositEntryT.Closed then
                    Error(CDText001)
                else
                    if DepositEntryT."Remaining Amount" > SalesHeaderT."QIX Deposit Amount Applied" then
                        Error(CDText002, DepositEntryT."Remaining Amount");
            end else
                Error(CDText003, SalesHeaderT."QIX Deposit Entry No.");

        if SalesHeaderT."QIX Deposit Correction" then begin
            SalesHeaderT.CalcFields("Outstanding Amount ($)");
            if -SalesHeaderT."QIX Deposit Amount Applied" <> SalesHeaderT."Outstanding Amount ($)" then
                Error(CDText004);
        end;
    end;

    procedure EditDeposit(var pDepositEntryT: Record "QIX Deposit Entry"; CurrFieldNo: Integer)
    begin
        //CD37.02
        DepositEntryT := pDepositEntryT;
        DepositEntryT.LockTable;
        DepositEntryT.Find;
        if DepositEntryT."Remaining Amount" <> 0 then begin
            if CurrFieldNo = DepositEntryT.FieldNo("Sales Order No.") then begin
                DepositEntryT."Sales Order No." := pDepositEntryT."Sales Order No.";
                DepositEntryT.Modify;
            end else
                Error('You cannot edit this field.');
        end else
            Error('Deposit Entry is fully applied and cannot be changed.');

        pDepositEntryT := DepositEntryT;
    end;
}

