codeunit 50003 "QIX Custom Procedures"
{
    Permissions = TableData "Sales Invoice Header" = rm;

    trigger OnRun()
    begin

    end;

    procedure GenJnlPostLine_PostCustDeposit(var GenJnlLine: Record "Gen. Journal Line"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    var
        DtldCustLedgEntry: Record "Detailed Cust. Ledg. Entry";
        Currency: Record Currency;
        GenPostingSetup: Record "General Posting Setup";
        NTNBillPaymentHeader: Record "NTN Bill Payment Header";
        TotalAmountUSD: Decimal;
        TotalAmountAddCurr: Decimal;
        PaymentDiscAcc: Code[20];
        DtldCustLedgEntryNoOffset: Integer;
        DtldCVLedgEntryBuf: Record "Detailed CV Ledg. Entry Buffer" temporary;
        Cust: Record Customer;
        CustPostingGr: Record "Customer Posting Group";
        CustLedgEntry: Record "Cust. Ledger Entry";
        GLEntry: Record "G/L Entry";
        DepositEntryT: Record "QIX Deposit Entry";
        SalesHeaderT: Record "Sales Header";
        DepositSetupT: Record "QIX Deposit Setup";
        GLSetup: Record "General Ledger Setup";
        AddCurrencyCode: Code[10];
    begin
        GLSetup.Get();
        AddCurrencyCode := GLSetup."Additional Reporting Currency";

        IF GenJnlLine."QIX From NTN Bill Payment" then
            EXIT;

        //CD  {PostCustDeposit}
        TotalAmountUSD := 0;
        TotalAmountAddCurr := 0;
        with GenJnlLine do begin
            if GenJnlLine."Account Type" = GenJnlLine."Account Type"::Customer then begin
                if Cust."No." <> "Account No." then
                    Cust.Get("Account No.");
                Cust.CheckBlockedCustOnJnls(Cust, "Document Type", true);
                TestField("Currency Code", Cust."Currency Code");

                if "Posting Group" = '' then begin
                    Cust.TestField("Customer Posting Group");
                    "Posting Group" := Cust."Customer Posting Group";
                end;
                CustPostingGr.Get("Posting Group");
                CustPostingGr.TestField("QIX Deposit Account");

                DtldCVLedgEntryBuf.DeleteAll;
                DtldCVLedgEntryBuf.Init;
                DtldCVLedgEntryBuf."CV Ledger Entry No." := CustLedgEntry."Entry No.";
                DtldCVLedgEntryBuf."Entry Type" := DtldCVLedgEntryBuf."Entry Type"::"Initial Entry";
                DtldCVLedgEntryBuf."Posting Date" := "Posting Date";
                DtldCVLedgEntryBuf."Document Type" := "Document Type";
                DtldCVLedgEntryBuf."Document No." := "Document No.";
                DtldCVLedgEntryBuf.Amount := Amount;
                DtldCVLedgEntryBuf."Amount (LCY)" := "Amount (LCY)";
                DtldCVLedgEntryBuf."Additional-Currency Amount" := Amount;
                DtldCVLedgEntryBuf."CV No." := "Account No.";
                DtldCVLedgEntryBuf."Currency Code" := "Currency Code";
                DtldCVLedgEntryBuf."User ID" := UserId;
                DtldCVLedgEntryBuf."Initial Entry Due Date" := "Due Date";
                DtldCVLedgEntryBuf."Initial Entry Global Dim. 1" := "Shortcut Dimension 1 Code";
                DtldCVLedgEntryBuf."Initial Entry Global Dim. 2" := "Shortcut Dimension 2 Code";
                DtldCVLedgEntryBuf."Initial Document Type" := "Document Type";
                if DtldCustLedgEntry.Find('+') then
                    DtldCustLedgEntryNoOffset := DtldCustLedgEntry."Entry No."
                else
                    DtldCustLedgEntryNoOffset := 0;

                TotalAmountUSD := TotalAmountUSD + DtldCVLedgEntryBuf."Amount (LCY)";
                TotalAmountAddCurr :=
                    TotalAmountAddCurr + DtldCVLedgEntryBuf."Additional-Currency Amount";

                // Post automatic entries.
                if (DtldCVLedgEntryBuf."Amount (LCY)" <> 0) or
                  ((GLSetup."Additional Reporting Currency" <> '') and
                  (DtldCVLedgEntryBuf."Additional-Currency Amount" <> 0))
                then
                    case DtldCVLedgEntryBuf."Entry Type" of
                        DtldCVLedgEntryBuf."Entry Type"::"Initial Entry":
                            ;
                        DtldCVLedgEntryBuf."Entry Type"::Application:
                            ;
                        DtldCVLedgEntryBuf."Entry Type"::"Unrealized Loss":
                            begin
                                if Currency.Code <> DtldCVLedgEntryBuf."Currency Code" then begin
                                    if DtldCVLedgEntryBuf."Currency Code" = '' then
                                        Clear(Currency)
                                    else
                                        Currency.Get(DtldCVLedgEntryBuf."Currency Code");
                                end;
                                CheckNonAddCurrCodeOccurred(Currency.Code, AddCurrencyCode);
                                Currency.TestField("Unrealized Losses Acc.");
                                GenJnlPostLine.InitGLEntry(
                                  //>> QIX01.01.01_MBE Start
                                  GenJnlLine, GLEntry,
                                  //<< QIX01.01.01_MBE End
                                  Currency."Unrealized Losses Acc.", -DtldCVLedgEntryBuf."Amount (LCY)",
                                  0, DtldCVLedgEntryBuf."Currency Code" = GLSetup."Additional Reporting Currency",
                                  true);
                                GenJnlPostLine.InsertGLEntry(
                                //>> QIX01.01.01_MBE Start
                                GenJnlLine, GLEntry,
                                //<< QIX01.01.01_MBE End
                                true);
                            end;
                        else
                            DtldCVLedgEntryBuf.FieldError("Entry Type");
                    end;       //end CASE

                // Post to Deposit Account
                if (TotalAmountUSD <> 0) or
                   (TotalAmountAddCurr <> 0) and (GLSetup."Additional Reporting Currency" <> '')
                then begin
                    GenJnlPostLine.InitGLEntry(
                      //>> QIX01.01.01_MBE Start
                      GenJnlLine, GLEntry,
                      //<< QIX01.01.01_MBE End
                      CustPostingGr."QIX Deposit Account", TotalAmountUSD, TotalAmountAddCurr, true, true);
                    GLEntry."Bal. Account Type" := GenJnlLine."Bal. Account Type";
                    GLEntry."Bal. Account No." := GenJnlLine."Bal. Account No.";
                    GenJnlPostLine.InsertGLEntry(
                    //>> QIX01.01.01_MBE Start
                    GenJnlLine, GLEntry,
                    //<< QIX01.01.01_MBE End
                    true);
                end;
            end;

            // Insert Deposit Entry
            //DepositEntryT.SETCURRENTKEY("Document No.","Posting Date");
            DepositEntryT.Reset;
            DepositEntryT.SetCurrentKey("Document No.", "Customer No.", "Sales Order No.");
            DepositEntryT.SetFilter("Document No.", GenJnlLine."Document No.");
            DepositEntryT.SetFilter("Customer No.", GenJnlLine."Account No.");
            IF GenJnlLine."QIX From NTN Bill Payment" then
                DepositEntryT.SetFilter("QIX NTN Bill Payment No.", GenJnlLine."QIX NTN Bill Payment No.")
            ELSE
                DepositEntryT.SetFilter("Sales Order No.", GenJnlLine."QIX Sales Order No.");  //CD37.03
            DepositEntryT.SetRange(Closed, false);
            if DepositEntryT.Find('-') then begin
                DepositEntryT."Remaining Amount" := DepositEntryT."Remaining Amount" + GenJnlLine.Amount;
                DepositEntryT.Amount := DepositEntryT.Amount + GenJnlLine.Amount;
                if DepositEntryT."Remaining Amount" = 0 then
                    DepositEntryT.Closed := true;
                DepositEntryT.Modify;
                DepositEntryT.Reset;
                if DepositEntryT.Find('+') then
                    DepositEntryT."Entry No." := DepositEntryT."Entry No." + 1
                else
                    DepositEntryT."Entry No." := 1;
                DepositEntryT."Customer No." := GenJnlLine."Account No.";
                DepositEntryT."Posting Date" := GenJnlLine."Posting Date";
                DepositEntryT.Amount := GenJnlLine.Amount;
                DepositEntryT."Remaining Amount" := 0;
                DepositEntryT."Document No." := GenJnlLine."Document No.";
                DepositEntryT.Closed := true;
                DepositEntryT."Currency Code" := GenJnlLine."Currency Code"; //AXJSTMISC
                DepositEntryT.Insert;
            end else begin
                DepositEntryT.Reset;
                if DepositEntryT.Find('+') then
                    DepositEntryT."Entry No." := DepositEntryT."Entry No." + 1
                else
                    DepositEntryT."Entry No." := 1;
                DepositEntryT."Customer No." := GenJnlLine."Account No.";
                DepositEntryT."Posting Date" := GenJnlLine."Posting Date";
                DepositEntryT."Customer Posting Group" := GenJnlLine."Posting Group";
                DepositEntryT."Deposit Account No." := CustPostingGr."QIX Deposit Account";
                DepositEntryT.Amount := GenJnlLine.Amount;
                DepositEntryT."Remaining Amount" := GenJnlLine.Amount;
                DepositEntryT."Document No." := GenJnlLine."Document No.";
                DepositEntryT."Shortcut Dimension 1 Code" := GenJnlLine."Shortcut Dimension 1 Code";
                DepositEntryT."Shortcut Dimension 2 Code" := GenJnlLine."Shortcut Dimension 2 Code";
                //>> QIX01.01.01_MBE Start                
                DepositEntryT."Dimension Set ID" := GenJnlLine."Dimension Set ID";
                //<< QIX01.01.01_MBE End                
                DepositEntryT.Closed := false;
                DepositEntryT."Sales Order No." := GenJnlLine."QIX Sales Order No.";
                //<AXJST00004>
                DepositEntryT."QIX NTN Bill Payment No." := GenJnlLine."QIX NTN Bill Payment No.";
                if GenJnlLine.GetgblnCashReceipt() then
                    DepositEntryT."Reference No." := GenJnlLine."External Document No."
                else
                    DepositEntryT."Reference No." := GenJnlLine."QIX Reference No.";
                //</AXJST00004>
                DepositEntryT."Currency Code" := GenJnlLine."Currency Code"; //AXJSTMISC
                DepositEntryT.Insert;
            end;

            if SalesHeaderT.Get(SalesHeaderT."Document Type"::Order, GenJnlLine."QIX Sales Order No.") then begin
                //CD37.02 - don't want to overwrite the original or first deposit entry
                DepositSetupT.Get;
                if DepositSetupT."Auto Attach First Deposit" then
                    if SalesHeaderT."QIX Deposit Entry No." = 0 then begin
                        SalesHeaderT."QIX Deposit Entry Posted" := true;
                        SalesHeaderT."QIX Deposit Entry No." := DepositEntryT."Entry No.";
                        SalesHeaderT."QIX Deposit Entry" := false;
                        SalesHeaderT."QIX Deposit Amount Applied" := DepositEntryT."Remaining Amount";
                        SalesHeaderT."QIX Deposit Entry Doc. No." := '';
                        SalesHeaderT."QIX Deposit Entry Amount" := 0;
                        SalesHeaderT.Modify;
                    end;
            end;

            IF NTNBillPaymentHeader.Get(GenJnlLine."QIX NTN Bill Payment No.") then BEGIN
                DepositSetupT.Get;
                if DepositSetupT."Auto Attach First Deposit" then
                    if NTNBillPaymentHeader."QIX Posted Deposit No." = '' then begin
                        NTNBillPaymentHeader."QIX Posted Deposit" := true;
                        NTNBillPaymentHeader."QIX Posted Deposit No." := FORMAT(DepositEntryT."Entry No.");
                        NTNBillPaymentHeader."QIX Deposit Entry" := false;
                        NTNBillPaymentHeader."QIX Deposit Amount" := DepositEntryT."Remaining Amount";
                    end;
                NTNBillPaymentHeader."QIX Deposit Jnl Line No." := 0;
                NTNBillPaymentHeader.Modify;
            END;

            //>> QIX01.01.01_MBE Start
            //TempJnlLineDimT.RESET;
            //TempJnlLineDimT.DELETEALL;
            //DimMgt.CopyJnlLineDimToJnlLineDim(TempJnlLineDimT2,TempJnlLineDimT);

            //DimMgt.MoveJnlLineDimToLedgEntryDim(
            //  TempJnlLineDim,DATABASE::"Deposit Entry",DepositEntryT."Entry No.");
            //<< QIX01.01.01_MBE End
        end;
    end;

    local procedure CheckNonAddCurrCodeOccurred(CurrencyCode: Code[10]; AddCurrencyCode: Code[10]): Boolean
    var
        NonAddCurrCodeOccured: Boolean;
    begin
        NonAddCurrCodeOccured :=
          NonAddCurrCodeOccured or (AddCurrencyCode <> CurrencyCode);
        exit(NonAddCurrCodeOccured);
    end;

    procedure SalesPost_axjstPostBOMJournalLine()
    var
        lrecLineNo: Integer;
        lcodDocNo: Code[20];
        lcduNoSeriesMgt: Codeunit NoSeriesManagement;
        lrecSalesLine: Record "Sales Line";
        DimMgt: Codeunit DimensionManagement;
    begin
        //>> QIX01.01.01_MVZ Start
        /*
        CLEAR(lcduBOMPost);
        lrecSalesLine.RESET;
        lrecSalesLine.SETRANGE("Document Type", SalesHeader."Document Type");
        lrecSalesLine.SETRANGE("Document No.", SalesHeader."No.");
        lrecSalesLine.SETRANGE(Type, lrecSalesLine.Type::Item);
        IF lrecSalesLine.FIND('-') THEN BEGIN
          REPEAT
            IF lrecSalesLine."Qty. to Ship" <> 0 THEN BEGIN
              IF grecItem.GET(lrecSalesLine."No.") THEN BEGIN
                grecItem.CALCFIELDS("Bill of Materials");
                IF grecItem."Bill of Materials" THEN BEGIN
        
                  lrecBOMJnlTemplate.RESET;
                  lrecBOMJnlTemplate.SETRANGE(lrecBOMJnlTemplate.Recurring, FALSE);
                  lrecBOMJnlTemplate.FIND('-');
                  lrecBOMJnlBatch.GET(lrecBOMJnlTemplate.Name, SalesSetup."Auto BOM Journal Batch");
        
                  lrecBOMExisLine.RESET;
                  lrecBOMExisLine.SETRANGE(lrecBOMExisLine."Journal Template Name", lrecBOMJnlTemplate.Name);
                  lrecBOMExisLine.SETRANGE("Journal Batch Name", SalesSetup."Auto BOM Journal Batch");
                  IF lrecBOMExisLine.FIND('+') THEN BEGIN
                    lrecLineNo := lrecBOMExisLine."Line No." + 10000;
                    lcodDocNo := lrecBOMExisLine."Document No.";
                  END ELSE BEGIN
                    lrecLineNo := 10000;
                    IF lrecBOMJnlBatch."No. Series" <> '' THEN BEGIN
                      CLEAR(lcduNoSeriesMgt);
                      lcodDocNo := lcduNoSeriesMgt.GetNextNo(lrecBOMJnlBatch."No. Series",SalesHeader."Posting Date", TRUE);
                    END;
                  END;
        
                  lrecBOMLine.INIT;
                  lrecBOMLine.VALIDATE("Journal Template Name", lrecBOMJnlTemplate.Name);
                  lrecBOMLine.VALIDATE("Journal Batch Name", SalesSetup."Auto BOM Journal Batch");
                  lrecBOMLine.VALIDATE("Line No.", lrecLineNo);
                  lrecBOMLine.VALIDATE("Posting Date", SalesHeader."Posting Date");
                  lrecBOMLine.VALIDATE("Document No.", lcodDocNo);
                  lrecBOMLine.VALIDATE("Source Code", lrecBOMJnlTemplate."Source Code");
                  lrecBOMLine.VALIDATE("Reason Code", lrecBOMJnlBatch."Reason Code");
                  lrecBOMLine.VALIDATE("Posting No. Series", lrecBOMJnlBatch."Posting No. Series");
                  lrecBOMLine.VALIDATE("Item No.", lrecSalesLine."No.");
                  lrecBOMLine.VALIDATE("Location Code", lrecSalesLine."Location Code");
                  lrecBOMLine.VALIDATE(Quantity, lrecSalesLine."Qty. to Ship");
                  lrecBOMLine.INSERT;
                  //copy dimensions
        
                  lrecTempJnlLineDim.DELETEALL;
                  lrecDocDim.RESET;
                  lrecDocDim.SETRANGE("Table ID",DATABASE::"Sales Line");
                  lrecDocDim.SETRANGE("Document Type",SalesHeader."Document Type");
                  lrecDocDim.SETRANGE("Document No.",SalesHeader."No.");
                  lrecDocDim.SETRANGE("Line No.", lrecSalesLine."Line No.");
                  DimMgt.CopyDocDimToJnlLineDim(lrecDocDim,lrecTempJnlLineDim);
                  lcduBOMPost.RunWithCheck(lrecBOMLine,lrecTempJnlLineDim);
                END;
              END;
            END;
          UNTIL lrecSalesLine.NEXT = 0;
        END;
        
        lrecBOMLine.RESET;
        lrecBOMLine.SETRANGE("Journal Template Name", lrecBOMJnlTemplate.Name);
        lrecBOMLine.SETRANGE("Journal Batch Name", SalesSetup."Auto BOM Journal Batch");
        IF lrecBOMLine.FIND('-') THEN BEGIN
          REPEAT
            lrecBOMLine.DELETE;
          UNTIL lrecBOMLine.NEXT = 0;
        END;
        */
        //<< QIX01.01.01_MVZ End

    end;

    procedure SalesPost_PostDeposite(var SalesHeader: Record "Sales Header"; var SalesInvHeader: Record "Sales Invoice Header"; GenJnlLineDocNo: Code[20]; GenJnlLineExtDocNo: Code[35]; GenJnlLineDocType: Enum "Gen. Journal Document Type"; SrcCode: Code[10]; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    var
        GenJnlLine: Record "Gen. Journal Line";
        CustLedgEntry: Record "Cust. Ledger Entry";
        CustPostingGr: Record "Customer Posting Group";
        NextEntryNo: Integer;
        NextTransactionNo: Integer;
        DepositEntryT: Record "QIX Deposit Entry";
        DepJnlLine: Record "QIX Deposit Journal Line";
        DepJnlPostLine: Codeunit "QIX Deposit Jnl.-Post Line";
        CDText001: Label 'The Deposit you are applying is closed.';
        BankAccLedgEntry: Record "Bank Account Ledger Entry";
        BankAcc: Record "Bank Account";
        DepositJnlPost: Codeunit "QIX Deposit Jnl.-Post Line";
        grecItem: Record Item;
        grecPaymentMethodcode: Record "Payment Method";
        GLEntry: Record "G/L Entry";
    begin
        with SalesHeader do begin
            if SalesHeader."QIX Deposit Amount Applied" = 0 then
                exit;

            DepositEntryT.Get(SalesHeader."QIX Deposit Entry No.");
            if DepositEntryT.Closed then
                Error(CDText001);

            if "Document Type" = "Document Type"::"Credit Memo" then
                SalesHeader."QIX Deposit Amount Applied" := -(SalesHeader."QIX Deposit Amount Applied");

            SalesHeader.CalcFields("QIX Deposit Document No.", "QIX Deposit Amount", "QIX Deposit Posting Date");
            SalesInvHeader."QIX Deposit Posting Date" := SalesHeader."QIX Deposit Posting Date";
            SalesInvHeader."QIX Deposit Document No." := SalesHeader."QIX Deposit Document No.";
            SalesInvHeader.Modify;
            //Other fields transfered automatically

            // Post Deposit similar to Post customer entry
            //Window.UPDATE(4,1);
            GenJnlLine.Init;
            GenJnlLine."Posting Date" := "Posting Date";
            GenJnlLine."Document Date" := "Document Date";
            GenJnlLine.Description := 'Deposit Doc #' + SalesHeader."QIX Deposit Document No.";
            GenJnlLine."Shortcut Dimension 1 Code" := "Shortcut Dimension 1 Code";
            GenJnlLine."Shortcut Dimension 2 Code" := "Shortcut Dimension 2 Code";
            //>> QIX01.01.01_MVZ Start
            GenJnlLine."Dimension Set ID" := "Dimension Set ID";
            //<< QIX01.01.01_MVZ End
            GenJnlLine."Reason Code" := "Reason Code";
            GenJnlLine."Account Type" := GenJnlLine."Account Type"::Customer;
            GenJnlLine."Account No." := "Bill-to Customer No.";
            GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
            GenJnlLine."QIX Deposit" := true;
            GenJnlLine."Document No." := GenJnlLineDocNo;
            GenJnlLine."External Document No." := GenJnlLineExtDocNo;
            GenJnlLine."Currency Code" := "Currency Code";
            GenJnlLine.Amount := SalesHeader."QIX Deposit Amount Applied";
            GenJnlLine."Amount (LCY)" := Round(SalesHeader."QIX Deposit Amount Applied");
            if SalesHeader."Currency Code" = '' then
                GenJnlLine."Currency Factor" := 1
            else
                GenJnlLine."Currency Factor" := SalesHeader."Currency Factor";
            GenJnlLine.Correction := Correction;
            GenJnlLine."QIX Deposit Correction" := "QIX Deposit Correction";
            GenJnlLine."Bill-to/Pay-to No." := "Sell-to Customer No.";
            GenJnlLine."Salespers./Purch. Code" := "Salesperson Code";
            GenJnlLine."System-Created Entry" := true;
            GenJnlLine."On Hold" := "On Hold";
            GenJnlLine."Applies-to Doc. Type" := GenJnlLineDocType;
            GenJnlLine."Applies-to Doc. No." := GenJnlLineDocNo;
            GenJnlLine."Allow Application" := "Bal. Account No." = '';
            GenJnlLine."Due Date" := "Due Date";
            GenJnlLine."Source Type" := GenJnlLine."Source Type"::Customer;
            GenJnlLine."Source No." := "Bill-to Customer No.";
            GenJnlLine."Source Code" := SrcCode;
            GenJnlLine."Posting No. Series" := "Posting No. Series";
            //<AXJST00004>
            GenJnlLine."QIX Reference No." := DepositEntryT."Reference No.";
            //</AXJST00004>

            //CD37.02
            GenJnlLine."QIX Applied Deposit Entry No." := SalesHeader."QIX Deposit Entry No.";
            //

            //>> QIX01.01.01_MVZ Start
            //TempJnlLineDim.DELETEALL;
            //TempDocDim.RESET;
            //TempDocDim.SETRANGE("Table ID",DATABASE::"Sales Header");
            //DimMgt.CopyDocDimToJnlLineDim(TempDocDim,TempJnlLineDim);
            //GenJnlPostLine.RunWithCheck(GenJnlLine,TempJnlLineDim);
            GenJnlPostLine.RunWithCheck(GenJnlLine);
            //<< QIX01.01.01_MVZ End

            // Post Deposit similar to Balance Account
            //  Window.UPDATE(5,1);      the Deposit bal acct Posting
            if "QIX Deposit Correction" = false then begin
                CustLedgEntry.Find('+');
                CustPostingGr.Get(SalesHeader."Customer Posting Group");
                GenJnlLine.Init;
                GenJnlLine."Posting Date" := "Posting Date";
                GenJnlLine."Document Date" := "Document Date";
                GenJnlLine.Description := "Posting Description";
                GenJnlLine."Shortcut Dimension 1 Code" := "Shortcut Dimension 1 Code";
                GenJnlLine."Shortcut Dimension 2 Code" := "Shortcut Dimension 2 Code";
                //>> QIX01.01.01_MVZ Start
                GenJnlLine."Dimension Set ID" := "Dimension Set ID";
                //<< QIX01.01.01_MVZ End
                GenJnlLine."Reason Code" := "Reason Code";
                GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
                GenJnlLine."Account No." := DepositEntryT."Deposit Account No.";      //reverse from where it originally went
                GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
                GenJnlLine."QIX Deposit" := true;
                GenJnlLine."Document No." := GenJnlLineDocNo;
                GenJnlLine."External Document No." := GenJnlLineExtDocNo;
                GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"Bank Account";
                GenJnlLine."Bal. Account No." := "Bal. Account No.";
                GenJnlLine."Currency Code" := "Currency Code";
                GenJnlLine.Amount := -SalesHeader."QIX Deposit Amount Applied";
                GenJnlLine."Amount (LCY)" :=
                  -Round(SalesHeader."QIX Deposit Amount Applied");
                if SalesHeader."Currency Code" = '' then
                    GenJnlLine."Currency Factor" := 1
                else
                    GenJnlLine."Currency Factor" := SalesHeader."Currency Factor";
                GenJnlLine."Applies-to Doc. Type" := GenJnlLineDocType;
                GenJnlLine."Applies-to Doc. No." := GenJnlLineDocNo;
                GenJnlLine."Source Type" := GenJnlLine."Source Type"::Customer;
                GenJnlLine."Source No." := "Bill-to Customer No.";
                GenJnlLine."Source Code" := SrcCode;
                GenJnlLine."Posting No. Series" := "Posting No. Series";
                GenJnlLine.Correction := Correction;
                //>> QIX01.01.01_MVZ Start
                //GenJnlPostLine.RunWithCheck(GenJnlLine,TempJnlLineDim);
                GenJnlPostLine.RunWithCheck(GenJnlLine);
                //<< QIX01.01.01_MVZ End

            end else begin                       //is deposit correction
                CustLedgEntry.Find('+');
                CustPostingGr.Get(SalesHeader."Customer Posting Group");
                GenJnlLine.Init;
                GenJnlLine."Posting Date" := "Posting Date";
                GenJnlLine."Document Date" := "Document Date";
                GenJnlLine.Description := "Posting Description";
                GenJnlLine."Shortcut Dimension 1 Code" := "Shortcut Dimension 1 Code";
                GenJnlLine."Shortcut Dimension 2 Code" := "Shortcut Dimension 2 Code";
                //>> QIX01.01.01_MVZ Start
                GenJnlLine."Dimension Set ID" := "Dimension Set ID";
                //<< QIX01.01.01_MVZ End
                GenJnlLine."Reason Code" := "Reason Code";
                GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
                GenJnlLine."Account No." := DepositEntryT."Deposit Account No.";      //reverse from where it originally went
                GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
                GenJnlLine."QIX Deposit" := true;
                GenJnlLine."Document No." := GenJnlLineDocNo;
                GenJnlLine."External Document No." := GenJnlLineExtDocNo;
                GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"Bank Account";
                GenJnlLine."Bal. Account No." := "Bal. Account No."; //blank
                GenJnlLine."Currency Code" := "Currency Code";
                GenJnlLine.Amount := -SalesHeader."QIX Deposit Amount Applied";
                GenJnlLine."Amount (LCY)" :=
                  -Round(SalesHeader."QIX Deposit Amount Applied");
                if SalesHeader."Currency Code" = '' then
                    GenJnlLine."Currency Factor" := 1
                else
                    GenJnlLine."Currency Factor" := SalesHeader."Currency Factor";
                GenJnlLine."Applies-to Doc. Type" := GenJnlLineDocType;
                GenJnlLine."Applies-to Doc. No." := GenJnlLineDocNo;
                GenJnlLine."Source Type" := GenJnlLine."Source Type"::Customer;
                GenJnlLine."Source No." := "Bill-to Customer No.";
                GenJnlLine."Source Code" := SrcCode;
                GenJnlLine."Posting No. Series" := "Posting No. Series";
                GenJnlLine.Correction := Correction;
                GenJnlLine."QIX Deposit Correction" := "QIX Deposit Correction";
                //>> QIX01.01.01_MVZ Start
                //GenJnlPostLine.RunWithCheck(GenJnlLine,TempJnlLineDim);
                GenJnlPostLine.RunWithCheck(GenJnlLine);
                //<< QIX01.01.01_MVZ End

                //Add Bank Ledger entry for corrections
                GLEntry.LockTable;
                if GLEntry.Find('+') then begin
                    NextEntryNo := GLEntry."Entry No.";
                    NextTransactionNo := GLEntry."Transaction No.";
                end;

                BankAccLedgEntry.LockTable;
                if BankAcc.Get("QIX Deposit Bank Account") then
                    BankAcc.TestField(Blocked, false);

                BankAccLedgEntry.Init;
                BankAccLedgEntry."Bank Account No." := "QIX Deposit Bank Account";
                BankAccLedgEntry."Posting Date" := "Posting Date";
                BankAccLedgEntry."Document Date" := "Document Date";
                BankAccLedgEntry."Document Type" := BankAccLedgEntry."Document Type"::Payment;
                BankAccLedgEntry."Document No." := GenJnlLineDocNo;
                BankAccLedgEntry."External Document No." := GenJnlLineExtDocNo;
                BankAccLedgEntry.Description := 'Deposit Correction';
                BankAccLedgEntry."Bank Acc. Posting Group" := BankAcc."Bank Acc. Posting Group";
                BankAccLedgEntry."Global Dimension 1 Code" := "Shortcut Dimension 1 Code";
                BankAccLedgEntry."Global Dimension 2 Code" := "Shortcut Dimension 2 Code";
                //>> QIX01.01.01_MVZ Start
                BankAccLedgEntry."Dimension Set ID" := "Dimension Set ID";
                //<< QIX01.01.01_MVZ End
                BankAccLedgEntry."Source Code" := SrcCode;
                BankAccLedgEntry."Journal Batch Name" := '';
                BankAccLedgEntry."Reason Code" := "Reason Code";
                BankAccLedgEntry."Entry No." := NextEntryNo;
                BankAccLedgEntry."Transaction No." := NextTransactionNo;
                BankAccLedgEntry."Currency Code" := "Currency Code";
                BankAccLedgEntry."QIX Deposit Correction" := "QIX Deposit Correction";
                if BankAcc."Currency Code" <> '' then
                    BankAccLedgEntry.Amount := SalesHeader."QIX Deposit Amount Applied"       //correction neg.
                else
                    BankAccLedgEntry.Amount := SalesHeader."QIX Deposit Amount Applied";
                BankAccLedgEntry."Amount (LCY)" := SalesHeader."QIX Deposit Amount Applied";
                BankAccLedgEntry."User ID" := UserId;
                if BankAccLedgEntry.Amount <> 0 then begin
                    BankAccLedgEntry.Open := true;
                    BankAccLedgEntry."Remaining Amount" := BankAccLedgEntry.Amount;
                end;
                BankAccLedgEntry.Positive := BankAccLedgEntry.Amount > 0;
                BankAccLedgEntry."Bal. Account Type" := "Bal. Account Type";
                BankAccLedgEntry."Bal. Account No." := "Bal. Account No.";
                if (BankAccLedgEntry.Amount > 0) and (not Correction) or
                    (BankAccLedgEntry."Amount (LCY)" > 0) and (not Correction) or
                    (BankAccLedgEntry.Amount < 0) and Correction or
                    (BankAccLedgEntry."Amount (LCY)" < 0) and Correction
                then begin
                    BankAccLedgEntry."Debit Amount" := BankAccLedgEntry.Amount;
                    BankAccLedgEntry."Credit Amount" := 0;
                    BankAccLedgEntry."Debit Amount (LCY)" := BankAccLedgEntry."Amount (LCY)";
                    BankAccLedgEntry."Credit Amount (LCY)" := 0;
                end else begin
                    BankAccLedgEntry."Debit Amount" := 0;
                    BankAccLedgEntry."Credit Amount" := -BankAccLedgEntry.Amount;
                    BankAccLedgEntry."Debit Amount (LCY)" := 0;
                    BankAccLedgEntry."Credit Amount (LCY)" := -BankAccLedgEntry."Amount (LCY)";
                end;
                //XferCustomFields.GenJnlLineTOBankAccLedgEntry(GenJnlLine,BankAccLedgEntry);
                BankAccLedgEntry.Insert;
                //DimMgt.MoveJnlLineDimToLedgEntryDim(
                //TempJnlLineDim,DATABASE::"Bank Account Ledger Entry",BankAccLedgEntry."Entry No.");
                //>> QIX01.01.01_MVZ Start
                //DepositJnlPost.CopyDocDimToLedgLineDim(TempDocDim,TempLedgLineDimT,NextEntryNo);
                //<< QIX01.01.01_MVZ End
                //............
            end;

            //  Post the deposit information.
            DepositEntryT.Get(SalesHeader."QIX Deposit Entry No.");
            DepJnlLine.Init;
            DepJnlLine."Deposit Entry No." := SalesHeader."QIX Deposit Entry No.";
            DepJnlLine."Deposit Amount" := SalesHeader."QIX Deposit Amount Applied";
            DepJnlLine."Sales Order No." := SalesHeader."No.";
            DepJnlLine."G/L Account" := DepositEntryT."Deposit Account No.";
            DepJnlLine."Posting Date" := "Posting Date";
            //  DepJnlLine."Document Type" := GenJnlLineDocType;
            DepJnlLine."Customer Posting Group" := SalesHeader."Customer Posting Group";
            DepJnlLine."Document No." := GenJnlLineDocNo;
            DepJnlLine."Source Code" := SrcCode;
            DepJnlLine."Shortcut Dimension 1 Code" := "Shortcut Dimension 1 Code";
            DepJnlLine."Shortcut Dimension 2 Code" := "Shortcut Dimension 2 Code";
            //>> QIX01.01.01_MVZ Start
            DepJnlLine."Dimension Set ID" := "Dimension Set ID";
            //<< QIX01.01.01_MVZ End
            DepJnlLine."Deposit Correction" := "QIX Deposit Correction";
            DepJnlPostLine.Run(DepJnlLine);

            //Update Deposit not open
            DepositEntryT.Get(SalesHeader."QIX Deposit Entry No.");
            if DepositEntryT."Remaining Amount" > SalesHeader."QIX Deposit Amount Applied" then
                Error(' %1 has an invalid deposit', "No.");
            DepositEntryT."Remaining Amount" := DepositEntryT."Remaining Amount" -
                                                SalesHeader."QIX Deposit Amount Applied";
            if DepositEntryT."Remaining Amount" = 0 then
                DepositEntryT.Closed := true;
            if DepositEntryT."Remaining Amount" < 0 then
                DepositEntryT.Closed := false;
            DepositEntryT.Modify;

            //clear deposit from sales order
            SalesHeader."QIX Deposit Entry No." := 0;
            SalesHeader."QIX Deposit Amount Applied" := 0;
            SalesHeader."QIX Deposit Correction" := false;
            SalesHeader."QIX Deposit Bank Account" := '';
        end;
    end;
}