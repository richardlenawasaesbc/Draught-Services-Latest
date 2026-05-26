tableextension 50024 "QIX Sales Line" extends "Sales Line"
{
    // //CD  For Deposit correction order
    //       Add new global variables
    //       Add new global text
    //       Add code
    fields
    {

        modify(Type)
        {
            trigger OnAfterValidate()
            var
                SalesHeader: Record "Sales Header";
                Currency: Record Currency;
                CDText000: Label 'The Bank Account %1 was not found.';
                CDText001: Label 'The Bank Accounts posting group %1 was not found.';
                BankAccT: Record "Bank Account";
                PostingGrpT: Record "Bank Account Posting Group";
            begin
                //CD
                if Type = Type::"G/L Account" then begin
                    GetSalesHeader(SalesHeader, Currency);
                    if SalesHeader."QIX Deposit Correction" then begin
                        if BankAccT.Get(SalesHeader."QIX Deposit Bank Account") then
                            BankAccT.TestField("Bank Acc. Posting Group")
                        else
                            Error(CDText000, SalesHeader."QIX Deposit Bank Account");
                        if PostingGrpT.Get(BankAccT."Bank Acc. Posting Group") then
                            PostingGrpT.TestField(PostingGrpT."G/L Account No.")
                        else
                            Error(CDText001, BankAccT."Bank Acc. Posting Group");
                        Validate("No.", PostingGrpT."G/L Account No.");
                    end;
                end;
            end;
        }

        modify("Unit Price")
        {
            trigger OnAfterValidate()
            begin
                Validate("QIX Original Unit Price");
            end;
        }

        field(50000; "QIX Original Unit Price"; Decimal)
        {
            Caption = 'Original Unit Price';
            Editable = false;

            trigger OnValidate()
            begin
                if "QIX Original Unit Price" <> "Unit Price" then
                    Validate("QIX Price Discrepancy", true)
                else
                    Validate("QIX Price Discrepancy", false);
            end;
        }
        field(50001; "QIX Price Discrepancy"; Boolean)
        {
            Caption = 'Price Discrepancy';
            Editable = false;
        }
    }

    trigger OnInsert()
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        Currency: Record Currency;
        LineErrorLbl: Label 'Correcting deposit orders can only have one line.';
    begin
        //CD
        GetSalesHeader(SalesHeader, Currency);
        if SalesHeader."QIX Deposit Correction" then begin
            SalesLine.SetRange("Document Type", "Document Type");
            SalesLine.SetRange("Document No.", "Document No.");
            if not SalesLine.IsEmpty() then
                Error(LineErrorLbl)
        end;
        //end cd
    end;
}

