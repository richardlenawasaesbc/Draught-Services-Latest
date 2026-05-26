codeunit 50001 "QIX Larrys Functions"
{

    trigger OnRun()
    begin
        //grecCustomer.SETRANGE("No.",'C06233');
        grecCustomer.ModifyAll("QIX Processed", false);
        //grecItem.MODIFYALL(Processed,FALSE);
        //grecItem.MODIFYALL("No. of Ledger Entries",0);
        //grecResource.MODIFYALL(Processed,FALSE);
        //grecSalesHeader.MODIFYALL(Processed,FALSE);
        //grecPurchaseHeader.MODIFYALL(Processed,FALSE);
    end;

    var
        grecCustomer: Record Customer;
        grecItem: Record Item;
        grecResource: Record Resource;
        grecSalesHeader: Record "Sales Header";
        grecPurchaseHeader: Record "Purchase Header";
}

