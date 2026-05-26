codeunit 70001 "QIX Release Sales Doc. for CD"
{
    // //CD      Copy of the Sales Release Codeunit #414
    // //CD37.02 Added the field "From Sales Order" in the Cash Receipts Journal so
    //           need to make it true when the release of a Deposit happens.
    // 
    // QIX01.01.01 27/05/2015 1CF_RPA Upgraded and redesigned to NAV2015
    //                            Added "Dimension Set ID"
    // 
    // QIX01.036 Modify Bank Account Ledger Entry
    //   01.12
    //     20151218CST: add code to update "Source Document No."
    // 
    // 20161013 QIX-001608 AKB: Correct call to DepositSetupT.GET

    TableNo = "Sales Header";

    trigger OnRun()
    var
        SalesLine: Record "Sales Line";
        TempTaxAmountLine0: Record "VAT Amount Line" temporary;
        TempTaxAmountLine1: Record "VAT Amount Line" temporary;
        NotOnlyDropShipment: Boolean;
    begin
        if Status = Status::Released then
            exit;

        TestField("On Hold", '');
        if ("Document Type" = "Document Type"::Quote) then
            if CheckCustomerCreated(true) then
                Get("Document Type"::Quote, "No.")
            else
                exit;

        TestField("Sell-to Customer No.");

        SalesLine.SetRange("Document Type", "Document Type");
        SalesLine.SetRange("Document No.", "No.");
        SalesLine.SetFilter(Type, '>0');
        SalesLine.SetFilter(Quantity, '<>0');
        if not SalesLine.Find('-') then
            Error(Text001, "Document Type", "No.");
        InvtSetup.Get;
        if (InvtSetup."Location Mandatory") then begin
            SalesLine.SetRange(Type, SalesLine.Type::Item);
            if SalesLine.Find('-') then
                repeat
                    SalesLine.TestField("Location Code");
                until SalesLine.Next = 0;
            SalesLine.SetFilter(Type, '>0');
        end;
        SalesLine.SetRange("Drop Shipment", false);
        NotOnlyDropShipment := SalesLine.Find('-');
        SalesLine.Reset;

        SalesSetup.Get;
        if SalesSetup."Calc. Inv. Discount" then begin
            CODEUNIT.Run(CODEUNIT::"Sales-Calc. Discount", SalesLine);
            Get("Document Type", "No.");
        end;

        Status := Status::Released;
        SalesLine.SetSalesHeader(Rec);
        if "Tax Area Code" = '' then begin  // VAT
            SalesLine.CalcVATAmountLines(0, Rec, SalesLine, TempTaxAmountLine0);
            SalesLine.CalcVATAmountLines(1, Rec, SalesLine, TempTaxAmountLine1);
            SalesLine.UpdateVATOnLines(0, Rec, SalesLine, TempTaxAmountLine0);
            SalesLine.UpdateVATOnLines(1, Rec, SalesLine, TempTaxAmountLine1);
        end else begin
            SalesLine.CalcSalesTaxLines(Rec, SalesLine);

        end;
        /*.....orig...moved to bottom
        MODIFY(TRUE);
        
        IF NOT SalesLine."Drop Shipment" THEN
          IF "Document Type" IN ["Document Type"::Order,"Document Type"::"Return Order"] THEN
            WhseSalesRelease.Release(Rec);
        .................*/
        //CD
        //<QIX-001608>
        DepositSetupT.Get;
        //</QIX-001608>

        if "QIX Deposit Entry" then begin
            if "Document Type" <> "Document Type"::Order then
                Error(CDText000);
            if "QIX Deposit Jnl Line No." <> 0 then begin
                if "QIX Deposit Entry Posted" = false then begin
                    GenJnlLineT.LockTable;
                    GenJnlLineT.SetRange("Journal Template Name", DepositSetupT."Journal Template Name");
                    GenJnlLineT.SetRange("Journal Batch Name", DepositSetupT."Journal Batch Name");
                    GenJnlLineT.SetRange("Line No.", "QIX Deposit Jnl Line No.");
                    if GenJnlLineT.Find('-') then begin    //test for same amount ... same doc no.
                        if GenJnlLineT."Document No." <> "QIX Deposit Entry Doc. No." then begin
                            GenJnlLineT."Document No." := "QIX Deposit Entry Doc. No.";
                            GenJnlLineT."QIX Source Document No." := GenJnlLineT."Document No.";  //<QIX01.036CST>
                            if GenJnlLineT.Amount <> "QIX Deposit Entry Amount" then
                                GenJnlLineT.Amount := "QIX Deposit Entry Amount";
                            GenJnlLineT.Modify;
                        end else
                            if GenJnlLineT.Amount <> "QIX Deposit Entry Amount" then begin
                                GenJnlLineT.Amount := "QIX Deposit Entry Amount";
                                GenJnlLineT.Modify;
                            end;
                    end;
                end;    //already posted
            end else begin                          //Deposit has not be sent to jnl
                if "QIX Deposit Entry Doc. No." = '' then
                    Error(CDText001);
                if "QIX Deposit Entry Amount" = 0 then
                    Error(CDText002);
                if "QIX Deposit Entry Amount" > 0 then
                    Error(CDText003);

                //<QIX-001608>
                //DepositSetupT.GET;
                //</QIX-001608>

                GenJnlLineT.LockTable;
                GenJnlLineT.SetRange("Journal Template Name", DepositSetupT."Journal Template Name");
                GenJnlLineT.SetRange("Journal Batch Name", DepositSetupT."Journal Batch Name");
                if not GenJnlLineT.Find('+') then
                    NextLineNo := 10000
                else
                    NextLineNo := GenJnlLineT."Line No." + 10000;

                GenJnlLineT2.Init;
                GenJnlLineT2."Journal Template Name" := DepositSetupT."Journal Template Name";
                GenJnlLineT2."Journal Batch Name" := DepositSetupT."Journal Batch Name";
                GenJnlLineT2."Line No." := NextLineNo;
                GenJnlLineT2."Account Type" := GenJnlLineT2."Account Type"::Customer;
                GenJnlLineT2.Validate("Account No.", "Bill-to Customer No.");
                GenJnlLineT2.Validate("Posting Date", Today);
                GenJnlLineT2."Shortcut Dimension 1 Code" := "Shortcut Dimension 1 Code";
                GenJnlLineT2."Shortcut Dimension 2 Code" := "Shortcut Dimension 2 Code";
                //>> QIX01.01.01_RPA Start
                GenJnlLineT2."Dimension Set ID" := "Dimension Set ID";
                //<< QIX01.01.01_RPA End
                GenJnlLineT2."Document Type" := GenJnlLineT2."Document Type"::Payment;
                GenJnlLineT2."QIX Deposit" := true;
                GenJnlLineT2."Document No." := "QIX Deposit Entry Doc. No.";
                GenJnlLineT2.Description := 'Deposit from SO ' + "No.";
                GenJnlLineT2."QIX Source Document No." := GenJnlLineT2."Document No.";  //<QIX01.036CST>
                GenJnlLineT2."Bal. Account Type" := DepositSetupT."Bal. Account Type";
                GenJnlLineT2.Validate("Bal. Account No.", DepositSetupT."Bal. Account No.");
                GenJnlLineT2.Validate(Amount, "QIX Deposit Entry Amount");
                GenJnlLineT2."QIX Sales Order No." := "No.";
                GenJnlLineT2."Source Code" := DepositSetupT."Source Code";
                //CD37.02
                GenJnlLineT2."QIX From Sales Order" := true;
                //
                GenJnlLineT2.Insert;
            end;

            "QIX Deposit Jnl Line No." := NextLineNo;
        end;

        /*...moved here from above...*/
        Modify(true);

        if not SalesLine."Drop Shipment" then
            if "Document Type" in ["Document Type"::Order, "Document Type"::"Return Order"] then
                WhseSalesRelease.Release(Rec);

    end;

    var
        Text001: Label 'There is nothing to release for %1 %2.';
        SalesSetup: Record "Sales & Receivables Setup";
        InvtSetup: Record "Inventory Setup";
        WhseSalesRelease: Codeunit "Whse.-Sales Release";
        DepositSetupT: Record "QIX Deposit Setup";
        GenJnlLineT: Record "Gen. Journal Line";
        GenJnlLineT2: Record "Gen. Journal Line";
        NextLineNo: Integer;
        CDText000: Label 'Document Deposits should only be entered on Orders.';
        CDText001: Label 'Deposits must have a document number.';
        CDText002: Label 'Deposits must have a dollar value.';
        CDText003: Label 'Deposit amounts must be negative.';

    procedure Reopen(var SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        TaxAmountDifference: Record "Sales Tax Amount Difference";
    begin
        with SalesHeader do begin
            if Status = Status::Open then
                exit;
            if "Document Type" in ["Document Type"::Order, "Document Type"::"Return Order"] then
                WhseSalesRelease.Reopen(SalesHeader);
            Status := Status::Open;
            SalesLine.SetSalesHeader(SalesHeader);
            SalesLine.SetRange("Document Type", "Document Type");
            SalesLine.SetRange("Document No.", "No.");
            SalesLine.SetFilter(Type, '>0');
            SalesLine.SetFilter(Quantity, '<>0');
            if SalesLine.Find('-') then
                repeat
                    SalesLine.Amount := 0;
                    SalesLine."Amount Including VAT" := 0;
                    SalesLine."VAT Base Amount" := 0;
                    SalesLine."VAT Difference" := 0;
                    SalesLine.InitOutstandingAmount;
                    SalesLine.Modify;
                until SalesLine.Next = 0;
            if "Tax Area Code" <> '' then
                TaxAmountDifference.ClearDocDifference(TaxAmountDifference."Document Product Area"::Sales, "Document Type", "No.");
            SalesLine.Reset;
            Modify(true);
        end;
    end;
}

