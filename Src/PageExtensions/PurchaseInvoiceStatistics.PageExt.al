pageextension 70037 "QIX Purchase Invoice Stat." extends "Purchase Invoice Statistics"
{
    trigger OnAfterGetRecord()
    var
        VendLedgEntry: Record "Vendor Ledger Entry";
    begin
        VendLedgEntry.SetCurrentKey("Document No.");
        VendLedgEntry.SetRange("Document No.", Rec."No.");
        VendLedgEntry.SetRange("Document Type", VendLedgEntry."Document Type"::Invoice);
        VendLedgEntry.SetRange("Vendor No.", Rec."Pay-to Vendor No.");
        if not VendLedgEntry.IsEmpty() then
            AmountLCY *= -1; //</QIX01.01.18CST>
    end;
}