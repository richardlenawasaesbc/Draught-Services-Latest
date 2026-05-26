codeunit 50002 "QIX Custom Subscribers"
{
    #region codeunit - Gen. Jnl.-Post Line
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'QIXOnBeforePostGenJnlLine', '', false, false)]
    local procedure BeforePostCustQIX(var GenJournalLine: Record "Gen. Journal Line"; var IsHandled: Boolean)
    var
        FinancialManagementProc: Codeunit "QIX Custom Procedures";
    begin
        if GenJournalLine."Account Type" <> GenJournalLine."Account Type"::Customer then
            exit;

        IF GenJournalLine."QIX From NTN Bill Payment" then
            exit;

        //>> QIX01.01.01_MBE Start
        //CD
        if not GenJournalLine.GetgblnCashReceipt() then begin
            if GenJournalLine."QIX Deposit" and GenJournalLine."QIX GL Deposit Post" then begin
                IsHandled := true;
            end
        end
        else
            if GenJournalLine."QIX Deposit" then begin
                IsHandled := true;
            end;
        //>> QIX01.01.01_MBE End
    end;
    #endregion

    #region Codeunit - Deposit-Post
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Deposit-Post", 'QIXOnBeforePostGenJnlLine', '', false, false)]
    local procedure BeforePostGenJnlLine(var GenJnlLine: Record "Gen. Journal Line"; DepositHeader: Record "Deposit Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; CurrLineNo: Integer)
    var
        PostedDepositLine: Record "Posted Deposit Line";
    begin
        //>> QIX01.01.01_RPA Start
        PostedDepositLine.Get(DepositHeader."No.", CurrLineNo);
        //<AXJST00006>
        GenJnlLine."QIX Reference No." := PostedDepositLine."QIX Reference No.";
        //</AXJST00006>
        //CD
        GenJnlLine."QIX Deposit" := PostedDepositLine."QIX Deposit on Order";
        if GenJnlLine."QIX Deposit" = true then
            GenJnlLine."QIX GL Deposit Post" := true
        else
            GenJnlLine."QIX GL Deposit Post" := false;
        //
        //<< QIX01.01.01_RPA End          
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Deposit-Post", 'OnBeforePostedDepositLineModify', '', false, false)]
    local procedure Cu10140_DepositPost_OnBeforePostedDepositLineModify(var PostedDepositLine: Record "Posted Deposit Line"; GenJnlLine: Record "Gen. Journal Line")
    var
        NTNBillPayment: Record "NTN Bill Payment Header";
    begin
        if GenJnlLine."Account Type" <> GenJnlLine."Account Type"::Customer then
            exit;

        IF GenJnlLine."QIX From NTN Bill Payment" then begin
            IF NTNBillPayment.GET(GenJnlLine."QIX NTN Bill Payment No.") THEN begin
                NTNBillPayment."QIX Posted Deposit" := TRUE;
                NTNBillPayment."QIX Posted Deposit No." := PostedDepositLine."Deposit No.";
                NTNBillPayment."QIX Deposit No." := '';
                NTNBillPayment."QIX Deposit Entry" := FALSE;
                NTNBillPayment.Modify;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Deposit-Post", 'QIXOnAfterPostGenJnlLine', '', false, false)]
    local procedure AfterPostCustQIX(var GenJnlLine: Record "Gen. Journal Line"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    var
        FinancialManagementProc: Codeunit "QIX Custom Procedures";
    begin
        if GenJnlLine."Account Type" <> GenJnlLine."Account Type"::Customer then
            exit;

        IF GenJnlLine."QIX From NTN Bill Payment" then
            exit;

        //>> QIX01.01.01_MBE Start
        //CD
        if not GenJnlLine.GetgblnCashReceipt() then begin
            if GenJnlLine."QIX Deposit" and GenJnlLine."QIX GL Deposit Post" then begin
                GenJnlLine."System-Created Entry" := true;
                GenJnlPostLine.ContinuePosting(GenJnlLine);
                FinancialManagementProc.GenJnlPostLine_PostCustDeposit(GenJnlLine, GenJnlPostLine);
                GenJnlPostLine.FinishPosting(GenJnlLine);
            end
        end
        else
            if GenJnlLine."QIX Deposit" then begin
                GenJnlLine."System-Created Entry" := true;
                GenJnlPostLine.ContinuePosting(GenJnlLine);
                FinancialManagementProc.GenJnlPostLine_PostCustDeposit(GenJnlLine, GenJnlPostLine);
                GenJnlPostLine.FinishPosting(GenJnlLine);
            end;
        //>> QIX01.01.01_MBE End
    end;
    #endregion
}