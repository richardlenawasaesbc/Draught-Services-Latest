codeunit 70017 "QIX Handheld Processing"
{

    trigger OnRun()
    begin
    end;

    var
        grecIntSetup: Record "QIX Integration Setup";

    procedure ProcessTransfers(var precBeltekTransfer: Record "QIX Beltek Transfers")
    var
        lrecItem: Record Item;
        lrecLocation: Record Location;
        lblnError: Boolean;
        ltxtError: Text[240];
        lrecItemJnl: Record "Item Journal Line";
        lintLineNo: Integer;
    begin
        grecIntSetup.Get();
        grecIntSetup.TestField(grecIntSetup."Item Jnl. Template");
        grecIntSetup.TestField("Item Jnl. Batch");


        if precBeltekTransfer.Find('-') then begin
            repeat
                lblnError := false;
                ltxtError := '';
                //Check Data fields...if any wrong, write error back to record and move on
                if not lrecLocation.Get(precBeltekTransfer."From Location") then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Location Code ' + precBeltekTransfer."From Location" + ' does not exist'
                    else
                        ltxtError += '; Location Code ' + precBeltekTransfer."From Location" + ' does not exist';
                end;
                //No longer care about To Location
                /*
                IF NOT lrecLocation.GET(precBeltekTransfer."To Location") THEN BEGIN
                  lblnError := TRUE;
                  IF ltxtError = '' THEN
                    ltxtError += 'Location Code ' + precBeltekTransfer."To Location" + ' does not exist'
                  ELSE
                   ltxtError += '; Location Code ' + precBeltekTransfer."To Location" + ' does not exist';

                END;
                */

                if not lrecItem.Get(precBeltekTransfer."Item No.") then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Item ' + precBeltekTransfer."Item No." + ' does not exist'
                    else
                        ltxtError += '; Item ' + precBeltekTransfer."Item No." + ' does not exist';

                end;

                if not lblnError then begin
                    //Create Item Journal
                    if precBeltekTransfer."Qty." <> 0 then begin
                        lrecItemJnl.SetRange("Journal Template Name", grecIntSetup."Item Jnl. Template");
                        lrecItemJnl.SetRange("Journal Batch Name", grecIntSetup."Item Jnl. Batch");
                        if lrecItemJnl.Find('+') then
                            lintLineNo := lrecItemJnl."Line No."
                        else
                            lintLineNo := 0;

                        lrecItemJnl.Reset;
                        lrecItemJnl.Init;
                        lrecItemJnl.Validate("Journal Template Name", grecIntSetup."Item Jnl. Template");
                        lrecItemJnl.Validate("Journal Batch Name", grecIntSetup."Item Jnl. Batch");
                        lrecItemJnl.Validate("Line No.", lintLineNo + 10000);
                        lrecItemJnl.Validate("Item No.", precBeltekTransfer."Item No.");
                        lrecItemJnl.Validate("Posting Date", precBeltekTransfer.Date);
                        /*
                        IF precBeltekTransfer."Qty." > 0 THEN
                          lrecItemJnl.VALIDATE("Entry Type",lrecItemJnl."Entry Type"::"Positive Adjmt.")
                        ELSE
                          lrecItemJnl.VALIDATE("Entry Type",lrecItemJnl."Entry Type"::"Negative Adjmt.");
                        */
                        if precBeltekTransfer."Qty." < 0 then
                            lrecItemJnl.Validate("Entry Type", lrecItemJnl."Entry Type"::"Positive Adjmt.")
                        else
                            lrecItemJnl.Validate("Entry Type", lrecItemJnl."Entry Type"::"Negative Adjmt.");

                        lrecItemJnl.Validate("Document No.", 'HANDHELD');
                        lrecItemJnl.Validate("Location Code", precBeltekTransfer."From Location");
                        lrecItemJnl.Validate(Quantity, Abs(precBeltekTransfer."Qty."));
                        lrecItemJnl.Insert;

                        precBeltekTransfer.Delete;
                    end;
                end else begin
                    precBeltekTransfer.Error := ltxtError;
                    precBeltekTransfer.Modify;
                end;
            until precBeltekTransfer.Next = 0;
        end else begin
            Message('Nothing to process.');
        end;

    end;

    procedure ProcessInvoices(var precBeltekInvoiceHeader: Record "QIX Beltek Invoice Header")
    var
        lblnError: Boolean;
        ltxtError: Text[240];
        lrecLocation: Record Location;
        lrecBeltekInvoiceLine: Record "QIX Beltek Invoice Line";
        lrecItem: Record Item;
        lrecResource: Record Resource;
        lintLineNo: Integer;
        lrecInvoiceHeader: Record "Sales Header";
        lrecInvoiceLine: Record "Sales Line";
        lrecBlanketHeader: Record "Sales Header";
        lrecBlanketLine: Record "Sales Line";
        lrecCustomer: Record Customer;
        lblnInvoiceLine: Boolean;
        lblnOrderLine: Boolean;
        lintType: Integer;
        lrecGPPG: Record "Gen. Product Posting Group";
        lcduBlanketToOrder: Codeunit "Blanket Sales Order to Order";
        lrecOrderHeader: Record "Sales Header";
        lrecOrderLine: Record "Sales Line";
        lcdeFirstOrderNo: Code[20];
        lcdeLastOrderNo: Code[20];
        lcdeFirstInvoiceNo: Code[20];
        lcdeLastInvoiceNo: Code[20];
        lrecBeltekReg: Record "QIX Beltek Register";
        lintRegNo: Integer;
        lrecResourceMapping: Record "QIX Beltek Resource Mapping";
        lrecTaxMapping: Record "QIX BelTek Tax Code Mapping";
    begin
        //------------------------------------------------------------------------------------------//
        /*
        Need to do one of the following:
        If the GPPG associated with the resource or item on the line is flagged as Pre-paid
          - Find the associated Blanket Order line that matches by Customer, Item/Resource and has
            an Outstanding Qty = Qty. on the line
          - If it finds it, populate the Qty. to Ship on the Blanket Order and Make Order
          - If it doesn't find it, treat line as an error
        
        If the GPPG associated with resource or item on the line is not flagged as Pre-paid
          - Create a Sales Invoice
        */
        //------------------------------------------------------------------------------------------//
        Clear(lcdeFirstOrderNo);
        Clear(lcdeLastOrderNo);
        Clear(lcdeFirstInvoiceNo);
        Clear(lcdeLastInvoiceNo);
        grecIntSetup.Get();

        if precBeltekInvoiceHeader.Find('-') then begin
            repeat
                Clear(lblnOrderLine);
                Clear(lblnInvoiceLine);
                lblnError := false;
                ltxtError := '';

                //Check Data fields...if any wrong, write error back to record and move on
                if not lrecLocation.Get(precBeltekInvoiceHeader."Warehouse No.") then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Location Code ' + precBeltekInvoiceHeader."Warehouse No." + ' does not exist'
                    else
                        ltxtError += '; Location Code ' + precBeltekInvoiceHeader."Warehouse No." + ' does not exist';
                end;

                lrecCustomer.SetCurrentKey("Search Name");
                lrecCustomer.SetRange("Search Name", precBeltekInvoiceHeader."Customer No.");
                if not lrecCustomer.Find('-') then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Customer ' + precBeltekInvoiceHeader."Customer No." + ' does not exist'
                    else
                        ltxtError += '; Customer ' + precBeltekInvoiceHeader."Customer No." + ' does not exist';
                end;

                //Now Check Lines
                lrecBeltekInvoiceLine.SetRange("Invoice No", precBeltekInvoiceHeader."Invoice No.");
                if lrecBeltekInvoiceLine.Find('-') then begin
                    repeat
                        lintType := 0;
                        if not lrecItem.Get(lrecBeltekInvoiceLine."Item No.") then begin
                            if not lrecResource.Get(lrecBeltekInvoiceLine."Item No.") then begin
                                lrecResourceMapping.SetRange("Alt. Resource Code", lrecBeltekInvoiceLine."Item No.");
                                if not lrecResourceMapping.Find('-') then begin
                                    lblnError := true;
                                    if ltxtError = '' then
                                        ltxtError += 'Item No. ' + lrecBeltekInvoiceLine."Item No." + ' does not exist'
                                    else
                                        ltxtError += '; Item No. ' + lrecBeltekInvoiceLine."Item No." + ' does not exist';
                                end else begin
                                    lrecResource.Get(lrecResourceMapping."Resource Code");
                                    lintType := 2;//Resource
                                end;
                            end else begin
                                lintType := 2;//Resource
                            end;
                        end else begin
                            lintType := 1; //Item
                        end;
                        if not lblnError then begin
                            //See if the lines can be linked to a valid Blanket Order
                            if lintType = 1 then begin
                                if lrecItem."Gen. Prod. Posting Group" <> '' then begin
                                    if (lrecGPPG.Get(lrecItem."Gen. Prod. Posting Group") and (lrecGPPG."QIX Prepaid")) then begin
                                        //See if there is an existing Blanket Order out there
                                        lrecBlanketLine.SetRange("Document Type", lrecBlanketLine."Document Type"::"Blanket Order");
                                        lrecBlanketLine.SetRange("Document No.");
                                        lrecBlanketLine.SetRange("Sell-to Customer No.", lrecCustomer."No.");
                                        lrecBlanketLine.SetRange(Type, lrecBlanketLine.Type::Item);
                                        lrecBlanketLine.SetRange("No.", lrecBeltekInvoiceLine."Item No.");
                                        lrecBlanketLine.SetFilter("Outstanding Quantity", '>=%1', lrecBeltekInvoiceLine.Quantity);
                                        if lrecBlanketLine.Find('-') then
                                            lblnOrderLine := true
                                        else
                                            lblnInvoiceLine := true;
                                    end else begin
                                        lblnInvoiceLine := true;
                                    end;
                                end else begin
                                    lblnInvoiceLine := true;
                                end;
                            end;
                            if lintType = 2 then begin
                                if lrecResource."Gen. Prod. Posting Group" <> '' then begin
                                    if (lrecGPPG.Get(lrecResource."Gen. Prod. Posting Group") and (lrecGPPG."QIX Prepaid")) then begin
                                        //See if there is an existing Blanket Order out there
                                        lrecBlanketLine.SetRange("Document Type", lrecBlanketLine."Document Type"::"Blanket Order");
                                        lrecBlanketLine.SetRange("Document No.");
                                        //lrecBlanketLine.SETRANGE("Sell-to Customer No.",lrecBeltekInvoiceLine."Customer No.");
                                        lrecBlanketLine.SetRange("Sell-to Customer No.", lrecCustomer."No.");
                                        lrecBlanketLine.SetRange(Type, lrecBlanketLine.Type::Resource);
                                        lrecBlanketLine.SetRange("No.", lrecResource."No.");
                                        lrecBlanketLine.SetFilter("Outstanding Quantity", '>=%1', lrecBeltekInvoiceLine.Quantity);
                                        if lrecBlanketLine.Find('-') then
                                            lblnOrderLine := true
                                        else
                                            lblnInvoiceLine := true;
                                    end else begin
                                        lblnInvoiceLine := true;
                                    end;
                                end else begin
                                    lblnInvoiceLine := true;
                                end;
                            end;
                        end;
                        //NEW
                        //Now, if header has anything but a charge amount, flag it as an order
                        if (precBeltekInvoiceHeader."Cash Amount" <> 0) or
                           (precBeltekInvoiceHeader."Check Amount" <> 0) or
                           (precBeltekInvoiceHeader."CC Amount" <> 0) or
                           (lrecCustomer."QIX Brewery Rep" = true) then begin
                            lblnOrderLine := true;
                            lrecBeltekInvoiceLine.Type := lrecBeltekInvoiceLine.Type::"Blanket Order";
                        end else begin
                            if lblnOrderLine then
                                lrecBeltekInvoiceLine.Type := lrecBeltekInvoiceLine.Type::"Blanket Order"
                            else
                                lrecBeltekInvoiceLine.Type := lrecBeltekInvoiceLine.Type::Invoice;
                        end;
                        lrecBeltekInvoiceLine.Modify;
                    until lrecBeltekInvoiceLine.Next = 0;
                end;

                //Create Either an Invoice or an Order (through Blanket Order)
                if not lblnError then begin
                    //Deciding Factor depends on the lines, not the header
                    if lblnOrderLine then begin
                        //This will be the Order creation
                        //Sales Order
                        Clear(lrecOrderHeader);
                        lrecOrderHeader.Reset;
                        lrecOrderHeader.Init;
                        lrecOrderHeader."Document Type" := lrecOrderHeader."Document Type"::Order;
                        lrecOrderHeader.Insert(true);

                        //<Registers>
                        if lcdeLastOrderNo = '' then begin
                            lcdeFirstOrderNo := lrecOrderHeader."No.";
                            lcdeLastOrderNo := lrecOrderHeader."No.";
                        end else begin
                            lcdeLastOrderNo := lrecOrderHeader."No.";
                        end;
                        //</Registers>

                        lrecCustomer.SetCurrentKey("Search Name");
                        lrecCustomer.SetRange("Search Name", precBeltekInvoiceHeader."Customer No.");
                        if lrecCustomer.Find('-') then;
                        lrecOrderHeader.Validate("Sell-to Customer No.", lrecCustomer."No.");
                        lrecOrderHeader.Validate("Location Code", precBeltekInvoiceHeader."Warehouse No.");
                        lrecOrderHeader.Validate("External Document No.", precBeltekInvoiceHeader."Invoice No.");
                        //
                        lrecOrderHeader.Validate("Order Date", precBeltekInvoiceHeader."Date Created");
                        lrecOrderHeader.Validate("Document Date", precBeltekInvoiceHeader."Date Created");
                        lrecOrderHeader."Salesperson Code" := precBeltekInvoiceHeader."Route No.";
                        lrecOrderHeader."Your Reference" := precBeltekInvoiceHeader."PO Number";
                        //
                        //<AXLEL>
                        if grecIntSetup."Use Route Admin. Taxes" then begin
                            if precBeltekInvoiceHeader."Tax Group No." <> 0 then begin
                                lrecTaxMapping.SetRange("Route Admin. Tax Group No.", precBeltekInvoiceHeader."Tax Group No.");
                                if lrecTaxMapping.Find('-') then begin
                                    lrecOrderHeader.Validate("Tax Area Code", lrecTaxMapping."Tax Area Code");
                                end;
                            end;
                        end;
                        //</AXLEL>
                        lrecOrderHeader.Modify(true);

                        lrecBeltekInvoiceLine.SetRange("Invoice No", precBeltekInvoiceHeader."Invoice No.");
                        if lrecBeltekInvoiceLine.Find('-') then begin
                            repeat
                                if lrecBeltekInvoiceLine.Quantity <> 0 then begin
                                    lrecOrderLine.Reset;
                                    lrecOrderLine.Init;
                                    lrecOrderLine.Validate("Document Type", lrecOrderLine."Document Type"::Order);
                                    lrecOrderLine.Validate("Document No.", lrecOrderHeader."No.");
                                    lrecOrderLine.Validate("Line No.", lrecBeltekInvoiceLine."Line No.");
                                    lrecOrderLine.Validate("Sell-to Customer No.", lrecCustomer."No.");

                                    if lrecItem.Get(lrecBeltekInvoiceLine."Item No.") then
                                        lrecOrderLine.Validate(lrecOrderLine.Type, lrecOrderLine.Type::Item)
                                    else
                                        lrecOrderLine.Validate(lrecOrderLine.Type, lrecOrderLine.Type::Resource);

                                    if lrecOrderLine.Type = lrecOrderLine.Type::Item then begin
                                        lrecOrderLine.Validate("No.", lrecBeltekInvoiceLine."Item No.");
                                    end else begin
                                        if lrecResource.Get(lrecBeltekInvoiceLine."Item No.") then begin
                                            lrecOrderLine.Validate("No.", lrecResource."No.");
                                        end else begin
                                            lrecResourceMapping.SetRange("Alt. Resource Code", lrecBeltekInvoiceLine."Item No.");
                                            if lrecResourceMapping.Find('-') then
                                                lrecOrderLine.Validate("No.", lrecResourceMapping."Resource Code");
                                        end;
                                    end;

                                    lrecOrderLine.Validate(Quantity, lrecBeltekInvoiceLine.Quantity);
                                    //
                                    lrecOrderLine.Validate("Unit Price", lrecBeltekInvoiceLine."Unit Price");
                                    lrecOrderLine.Validate("QIX Original Unit Price", lrecBeltekInvoiceLine."Unit Price");
                                    //
                                    //Blanket Order Line
                                    lrecBlanketLine.SetRange("Document Type", lrecBlanketLine."Document Type"::"Blanket Order");
                                    lrecBlanketLine.SetRange("Document No.");
                                    lrecBlanketLine.SetRange("Sell-to Customer No.", lrecCustomer."No.");
                                    lrecBlanketLine.SetRange(Type, lrecOrderLine.Type);

                                    lrecBlanketLine.SetRange("No.", lrecOrderLine."No.");

                                    lrecBlanketLine.SetFilter("Outstanding Quantity", '>=%1', lrecBeltekInvoiceLine.Quantity);
                                    if lrecBlanketLine.Find('-') then begin
                                        lrecOrderLine."Blanket Order No." := lrecBlanketLine."Document No.";
                                        lrecOrderLine."Blanket Order Line No." := lrecBlanketLine."Line No.";
                                        if lrecOrderLine."Tax Area Code" <> lrecBlanketLine."Tax Area Code" then
                                            lrecOrderLine.Validate("Tax Area Code", lrecBlanketLine."Tax Area Code");
                                    end;
                                    lrecOrderLine.Insert;
                                end;
                            until lrecBeltekInvoiceLine.Next = 0;
                            lrecBeltekInvoiceLine.DeleteAll;
                        end;
                    end else begin
                        //Sales Invoice
                        Clear(lrecInvoiceHeader);
                        lrecInvoiceHeader.Reset;
                        lrecInvoiceHeader.Init;
                        lrecInvoiceHeader."Document Type" := lrecInvoiceHeader."Document Type"::Invoice;
                        lrecInvoiceHeader.Insert(true);
                        //<Registers>
                        if lcdeLastInvoiceNo = '' then begin
                            lcdeFirstInvoiceNo := lrecInvoiceHeader."No.";
                            lcdeLastInvoiceNo := lrecInvoiceHeader."No.";
                        end else begin
                            lcdeLastInvoiceNo := lrecInvoiceHeader."No.";
                        end;
                        //</Registers>

                        lrecCustomer.SetCurrentKey("Search Name");
                        lrecCustomer.SetRange("Search Name", precBeltekInvoiceHeader."Customer No.");
                        if lrecCustomer.Find('-') then
                            lrecInvoiceHeader.Validate("Sell-to Customer No.", lrecCustomer."No.");
                        lrecInvoiceHeader.Validate("Location Code", precBeltekInvoiceHeader."Warehouse No.");
                        lrecInvoiceHeader.Validate("External Document No.", precBeltekInvoiceHeader."Invoice No.");
                        //Track Invoice No. too
                        //
                        lrecInvoiceHeader.Validate("Order Date", precBeltekInvoiceHeader."Date Created");
                        lrecInvoiceHeader.Validate("Document Date", precBeltekInvoiceHeader."Date Created");
                        lrecInvoiceHeader."Salesperson Code" := precBeltekInvoiceHeader."Sales Rep. No.";
                        lrecInvoiceHeader."Your Reference" := precBeltekInvoiceHeader."PO Number";
                        //
                        //<AXLEL>
                        if grecIntSetup."Use Route Admin. Taxes" then begin
                            if precBeltekInvoiceHeader."Tax Group No." <> 0 then begin
                                lrecTaxMapping.SetRange("Route Admin. Tax Group No.", precBeltekInvoiceHeader."Tax Group No.");
                                if lrecTaxMapping.Find('-') then begin
                                    lrecInvoiceHeader.Validate("Tax Area Code", lrecTaxMapping."Tax Area Code");
                                end;
                            end;
                        end;
                        //</AXLEL>

                        lrecInvoiceHeader.Modify(true);

                        lrecBeltekInvoiceLine.SetRange("Invoice No", precBeltekInvoiceHeader."Invoice No.");
                        if lrecBeltekInvoiceLine.Find('-') then begin
                            repeat
                                if lrecBeltekInvoiceLine.Quantity <> 0 then begin
                                    lrecInvoiceLine.Reset;
                                    lrecInvoiceLine.Init;
                                    lrecInvoiceLine.Validate("Document Type", lrecInvoiceLine."Document Type"::Invoice);
                                    lrecInvoiceLine.Validate("Document No.", lrecInvoiceHeader."No.");
                                    lrecInvoiceLine.Validate("Line No.", lrecBeltekInvoiceLine."Line No.");
                                    lrecInvoiceLine.Validate("Sell-to Customer No.", lrecCustomer."No.");

                                    if lrecItem.Get(lrecBeltekInvoiceLine."Item No.") then
                                        lrecInvoiceLine.Validate(lrecInvoiceLine.Type, lrecInvoiceLine.Type::Item)
                                    else
                                        lrecInvoiceLine.Validate(lrecInvoiceLine.Type, lrecInvoiceLine.Type::Resource);
                                    //lrecInvoiceLine.VALIDATE("No.",lrecBeltekInvoiceLine."Item No.");
                                    /*
                                    IF lrecInvoiceLine.Type = lrecInvoiceLine.Type::Item THEN
                                      lrecInvoiceLine.VALIDATE("No.",lrecBeltekInvoiceLine."Item No.")
                                    ELSE
                                      //lrecInvoiceLine.VALIDATE("No.",lrecResource."No.");
                                      lrecInvoiceLine.VALIDATE("No.",lrecBeltekInvoiceLine."Item No.");
                                    */

                                    if lrecInvoiceLine.Type = lrecInvoiceLine.Type::Item then begin
                                        lrecInvoiceLine.Validate("No.", lrecBeltekInvoiceLine."Item No.");
                                    end else begin
                                        //lrecInvoiceLine.VALIDATE("No.",lrecResource."No.");
                                        if lrecResource.Get(lrecBeltekInvoiceLine."Item No.") then begin
                                            lrecInvoiceLine.Validate("No.", lrecResource."No.");
                                        end else begin
                                            lrecResourceMapping.SetRange("Alt. Resource Code", lrecBeltekInvoiceLine."Item No.");
                                            if lrecResourceMapping.Find('-') then
                                                lrecInvoiceLine.Validate("No.", lrecResourceMapping."Resource Code");
                                        end;
                                    end;

                                    lrecInvoiceLine.Validate(Quantity, lrecBeltekInvoiceLine.Quantity);
                                    //
                                    lrecInvoiceLine.Validate("Unit Price", lrecBeltekInvoiceLine."Unit Price");
                                    lrecInvoiceLine.Validate("QIX Original Unit Price", lrecBeltekInvoiceLine."Unit Price");
                                    //
                                    lrecInvoiceLine.Insert;

                                end;
                            until lrecBeltekInvoiceLine.Next = 0;
                            lrecBeltekInvoiceLine.DeleteAll;
                        end;
                    end;
                    precBeltekInvoiceHeader.Delete;
                end else begin
                    precBeltekInvoiceHeader.Error := ltxtError;
                    precBeltekInvoiceHeader.Modify;
                end;
            until precBeltekInvoiceHeader.Next = 0;
        end else begin
            Message('Nothing to process.');
        end;
        //Create Registers
        if lcdeFirstOrderNo <> '' then begin
            lrecBeltekReg.LockTable;
            if lrecBeltekReg.Find('+') then
                lintRegNo := lrecBeltekReg."No." + 1
            else
                lintRegNo := 1;

            lrecBeltekReg.Init;
            lrecBeltekReg."No." := lintRegNo;
            lrecBeltekReg."From Doc. No." := lcdeFirstOrderNo;
            lrecBeltekReg."To Doc. No." := lcdeLastOrderNo;
            lrecBeltekReg."Creation Date" := Today;
            lrecBeltekReg.Type := lrecBeltekReg.Type::Order;
            lrecBeltekReg."User ID" := UserId;
            lrecBeltekReg.Insert;
        end;
        if lcdeFirstInvoiceNo <> '' then begin
            lrecBeltekReg.LockTable;
            if lrecBeltekReg.Find('+') then
                lintRegNo := lrecBeltekReg."No." + 1
            else
                lintRegNo := 1;

            lrecBeltekReg.Init;
            lrecBeltekReg."No." := lintRegNo;
            lrecBeltekReg."From Doc. No." := lcdeFirstInvoiceNo;
            lrecBeltekReg."To Doc. No." := lcdeLastInvoiceNo;
            lrecBeltekReg."Creation Date" := Today;
            lrecBeltekReg.Type := lrecBeltekReg.Type::Invoice;
            lrecBeltekReg."User ID" := UserId;
            lrecBeltekReg.Insert;

        end;

    end;

    procedure ProcessPurchOrders(var precBeltekPurchOrder: Record "QIX Beltek Purchase Header")
    var
        lblnError: Boolean;
        ltxtError: Text[240];
        lrecLocation: Record Location;
        lrecBeltekPurchLine: Record "QIX Beltek Purchase Line";
        lrecItem: Record Item;
        lrecItemJnl: Record "Item Journal Line";
        lintLineNo: Integer;
        lrecTransferHeader: Record "Transfer Header";
        lrecTransferLine: Record "Transfer Line";
        lcdeFirstOrderNo: Code[20];
        lcdeLastOrderNo: Code[20];
        lrecBeltekReg: Record "QIX Beltek Register";
        lintRegNo: Integer;
    begin
        grecIntSetup.Get();
        grecIntSetup.TestField(grecIntSetup."Item Jnl. Template");
        grecIntSetup.TestField("Item Jnl. Batch");
        grecIntSetup.TestField("Main Warehouse");

        if precBeltekPurchOrder.Find('-') then begin
            repeat
                lblnError := false;
                ltxtError := '';

                //Check Data fields...if any wrong, write error back to record and move on
                if not lrecLocation.Get(precBeltekPurchOrder."Warehouse No.") then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Location Code ' + precBeltekPurchOrder."Warehouse No." + ' does not exist'
                    else
                        ltxtError += '; Location Code ' + precBeltekPurchOrder."Warehouse No." + ' does not exist';
                end;

                if (precBeltekPurchOrder."Supplier No." <> grecIntSetup."Internal Supplier Code") and
                   (precBeltekPurchOrder."Supplier No." <> grecIntSetup."External Supplier Code") then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Supplier No.' + precBeltekPurchOrder."Supplier No." + ' does not exist'
                    else
                        ltxtError += '; Supplier No. ' + precBeltekPurchOrder."Supplier No." + ' does not exist';

                end;
                //Now Check Lines
                lrecBeltekPurchLine.SetRange("PO No.", precBeltekPurchOrder."PO No.");
                if lrecBeltekPurchLine.Find('-') then begin
                    repeat
                        if not lrecItem.Get(lrecBeltekPurchLine."Item No.") then begin
                            lblnError := true;
                            if ltxtError = '' then
                                ltxtError += 'Item No. ' + lrecBeltekPurchLine."Item No." + ' does not exist'
                            else
                                ltxtError += '; Item No. ' + lrecBeltekPurchLine."Item No." + ' does not exist';
                        end;
                    until lrecBeltekPurchLine.Next = 0;
                end;

                //Create Item Adjustment or Transfer Order if possible
                Clear(lcdeFirstOrderNo);
                Clear(lcdeLastOrderNo);

                if not lblnError then begin
                    if precBeltekPurchOrder."Supplier No." = grecIntSetup."Internal Supplier Code" then begin
                        //Transfer Order
                        //Header First
                        Clear(lrecTransferHeader);
                        lrecTransferHeader.Reset;

                        lrecTransferHeader.Init;
                        lrecTransferHeader.Insert(true);
                        //<Registers>
                        if lcdeLastOrderNo = '' then begin
                            lcdeFirstOrderNo := lrecTransferHeader."No.";
                            lcdeLastOrderNo := lrecTransferHeader."No.";
                        end else begin
                            lcdeLastOrderNo := lrecTransferHeader."No.";
                        end;
                        //</Registers>

                        lrecTransferHeader.Validate("Transfer-from Code", grecIntSetup."Main Warehouse");
                        lrecTransferHeader.Validate("Transfer-to Code", precBeltekPurchOrder."Warehouse No.");
                        lrecTransferHeader.Validate("QIX Beltek PO Number", precBeltekPurchOrder."PO No.");
                        lrecTransferHeader.Modify(true);

                        //Then Lines
                        lrecBeltekPurchLine.SetRange("PO No.", precBeltekPurchOrder."PO No.");
                        if lrecBeltekPurchLine.Find('-') then begin
                            lintLineNo := 0;
                            repeat
                                lintLineNo += 10000;
                                lrecTransferLine.Init;
                                lrecTransferLine.Validate("Document No.", lrecTransferHeader."No.");
                                lrecTransferLine.Validate("Line No.", lintLineNo);
                                lrecTransferLine.Validate("Item No.", lrecBeltekPurchLine."Item No.");
                                lrecTransferLine.Validate(Quantity, lrecBeltekPurchLine.Quantity);
                                //No longer want the Qty. to Ship to default
                                //lrecTransferLine.VALIDATE("Qty. to Ship",lrecBeltekPurchLine.Quantity);
                                lrecTransferLine.Insert;
                            until lrecBeltekPurchLine.Next = 0;
                            lrecBeltekPurchLine.DeleteAll;
                            precBeltekPurchOrder.Delete;
                        end;
                    end else begin
                        //External Order = Item Adjustment
                        lrecBeltekPurchLine.SetRange("PO No.", precBeltekPurchOrder."PO No.");
                        if lrecBeltekPurchLine.Find('-') then begin
                            repeat
                                if lrecBeltekPurchLine.Quantity <> 0 then begin
                                    lrecItemJnl.SetRange("Journal Template Name", grecIntSetup."Item Jnl. Template");
                                    lrecItemJnl.SetRange("Journal Batch Name", grecIntSetup."Item Jnl. Batch");
                                    if lrecItemJnl.Find('+') then
                                        lintLineNo := lrecItemJnl."Line No."
                                    else
                                        lintLineNo := 0;

                                    lrecItemJnl.Reset;
                                    lrecItemJnl.Init;
                                    lrecItemJnl.Validate("Journal Template Name", grecIntSetup."Item Jnl. Template");
                                    lrecItemJnl.Validate("Journal Batch Name", grecIntSetup."Item Jnl. Batch");
                                    lrecItemJnl.Validate("Line No.", lintLineNo + 10000);
                                    lrecItemJnl.Validate("Item No.", lrecBeltekPurchLine."Item No.");
                                    lrecItemJnl.Validate("Posting Date", precBeltekPurchOrder.Date);
                                    lrecItemJnl.Validate("Entry Type", lrecItemJnl."Entry Type"::"Positive Adjmt.");
                                    lrecItemJnl.Validate("Document No.", 'HANDHELD-PO');
                                    lrecItemJnl.Validate("Location Code", precBeltekPurchOrder."Warehouse No.");
                                    lrecItemJnl.Validate(Quantity, lrecBeltekPurchLine.Quantity);
                                    lrecItemJnl.Insert;

                                end;
                            until lrecBeltekPurchLine.Next = 0;
                            lrecBeltekPurchLine.DeleteAll;
                            precBeltekPurchOrder.Delete;
                        end;
                    end;
                end else begin
                    precBeltekPurchOrder.Error := ltxtError;
                    precBeltekPurchOrder.Modify;
                end;
            until precBeltekPurchOrder.Next = 0;
        end else begin
            Message('Nothing to process.');
        end;

        //Create Registers
        if lcdeFirstOrderNo <> '' then begin
            lrecBeltekReg.LockTable;
            if lrecBeltekReg.Find('+') then
                lintRegNo := lrecBeltekReg."No." + 1
            else
                lintRegNo := 1;

            lrecBeltekReg.Init;
            lrecBeltekReg."No." := lintRegNo;
            lrecBeltekReg."From Doc. No." := lcdeFirstOrderNo;
            lrecBeltekReg."To Doc. No." := lcdeLastOrderNo;
            lrecBeltekReg."Creation Date" := Today;
            lrecBeltekReg.Type := lrecBeltekReg.Type::Transfer;
            lrecBeltekReg."User ID" := UserId;
            lrecBeltekReg.Insert;
        end;
    end;

    procedure ProcessGRNs(var precBeltekGRNHeader: Record "QIX Beltek GRN Header")
    var
        lblnError: Boolean;
        ltxtError: Text[240];
        lrecLocation: Record Location;
        lrecBeltekGRNLine: Record "QIX Beltek GRN Line";
        lrecItem: Record Item;
        lrecTransferHeader: Record "Transfer Header";
        lrecTransferLine: Record "Transfer Line";
    begin
        //Needs to match up to an open Transfer Order
        grecIntSetup.Get();
        grecIntSetup.TestField("Main Warehouse");

        if precBeltekGRNHeader.Find('-') then begin
            repeat
                lblnError := false;
                ltxtError := '';
                //No need to check data other than seeing if we can find the appropriate Transfer Order and Line
                lrecTransferHeader.SetRange("QIX Beltek PO Number", precBeltekGRNHeader."Purchase Order No.");
                if not lrecTransferHeader.Find('-') then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Transfer Order for PO ' + precBeltekGRNHeader."Purchase Order No." + ' does not exist'
                    else
                        ltxtError += '; Transfer Order for PO ' + precBeltekGRNHeader."Purchase Order No." + ' does not exist';
                end;

                //Now Check Lines
                if not lblnError then begin
                    lrecBeltekGRNLine.SetRange("GRN No.", precBeltekGRNHeader."GRN No.");
                    if lrecBeltekGRNLine.Find('-') then begin
                        repeat
                            lrecTransferLine.SetRange("Document No.", lrecTransferHeader."No.");
                            lrecTransferLine.SetRange("Item No.", lrecBeltekGRNLine."Item No.");
                            lrecTransferLine.SetRange("Derived From Line No.", 0);
                            if not lrecTransferLine.Find('-') then begin
                                lblnError := true;
                                if ltxtError = '' then
                                    ltxtError += 'Item No. ' + lrecBeltekGRNLine."Item No." + ' does not exist on Order'
                                else
                                    ltxtError += '; Item No. ' + lrecBeltekGRNLine."Item No." + ' does not exist on Order';
                            end else begin
                                if lrecBeltekGRNLine.Quantity > lrecTransferLine."Quantity Shipped" then begin
                                    lblnError := true;
                                    if ltxtError = '' then
                                        ltxtError += 'Quantity ' + Format(lrecBeltekGRNLine.Quantity) + ' has not been shipped'
                                    else
                                        ltxtError += '; Quantity ' + Format(lrecBeltekGRNLine.Quantity) + ' has not been shipped';
                                end;
                            end;
                        until lrecBeltekGRNLine.Next = 0;
                    end;
                end;

                if not lblnError then begin
                    //Lines
                    lrecBeltekGRNLine.SetRange("GRN No.", precBeltekGRNHeader."GRN No.");
                    if lrecBeltekGRNLine.Find('-') then begin
                        repeat
                            lrecTransferLine.SetRange("Document No.", lrecTransferHeader."No.");
                            lrecTransferLine.SetRange("Item No.", lrecBeltekGRNLine."Item No.");
                            lrecTransferLine.SetRange("Derived From Line No.", 0);

                            if lrecTransferLine.Find('-') then begin
                                lrecTransferLine.Validate("Qty. to Receive", lrecBeltekGRNLine.Quantity);
                                lrecTransferLine.Modify;
                            end;
                        until lrecBeltekGRNLine.Next = 0;
                        lrecBeltekGRNLine.DeleteAll;
                        precBeltekGRNHeader.Delete;
                    end;
                end else begin
                    precBeltekGRNHeader.Error := ltxtError;
                    precBeltekGRNHeader.Modify;
                end;
            until precBeltekGRNHeader.Next = 0;
        end else begin
            Message('Nothing to process.');
        end;
    end;

    procedure CheckInvoices(var precBeltekInvoiceHeader: Record "QIX Beltek Invoice Header")
    var
        lblnError: Boolean;
        ltxtError: Text[240];
        lrecLocation: Record Location;
        lrecBeltekInvoiceLine: Record "QIX Beltek Invoice Line";
        lrecItem: Record Item;
        lrecResource: Record Resource;
        lintLineNo: Integer;
        lrecInvoiceHeader: Record "Sales Header";
        lrecInvoiceLine: Record "Sales Line";
        lrecBlanketHeader: Record "Sales Header";
        lrecBlanketLine: Record "Sales Line";
        lrecCustomer: Record Customer;
        lblnInvoiceLine: Boolean;
        lblnOrderLine: Boolean;
        lintType: Integer;
        lrecGPPG: Record "Gen. Product Posting Group";
        lcduBlanketToOrder: Codeunit "Blanket Sales Order to Order";
        lrecOrderHeader: Record "Sales Header";
        lrecOrderLine: Record "Sales Line";
        lcdeFirstOrderNo: Code[20];
        lcdeLastOrderNo: Code[20];
        lcdeFirstInvoiceNo: Code[20];
        lcdeLastInvoiceNo: Code[20];
        lrecBeltekReg: Record "QIX Beltek Register";
        lintRegNo: Integer;
        lrecResourceMapping: Record "QIX Beltek Resource Mapping";
    begin
        if precBeltekInvoiceHeader.Find('-') then begin
            repeat
                Clear(lblnOrderLine);
                Clear(lblnInvoiceLine);
                lblnError := false;
                ltxtError := '';

                //Check Data fields...if any wrong, write error back to record and move on
                if not lrecLocation.Get(precBeltekInvoiceHeader."Warehouse No.") then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Location Code ' + precBeltekInvoiceHeader."Warehouse No." + ' does not exist'
                    else
                        ltxtError += '; Location Code ' + precBeltekInvoiceHeader."Warehouse No." + ' does not exist';
                end;

                lrecCustomer.SetCurrentKey("Search Name");
                lrecCustomer.SetRange("Search Name", precBeltekInvoiceHeader."Customer No.");
                if not lrecCustomer.Find('-') then begin
                    lblnError := true;
                    if ltxtError = '' then
                        ltxtError += 'Customer ' + precBeltekInvoiceHeader."Customer No." + ' does not exist'
                    else
                        ltxtError += '; Customer ' + precBeltekInvoiceHeader."Customer No." + ' does not exist';
                end;

                //Now Check Lines
                lrecBeltekInvoiceLine.SetRange("Invoice No", precBeltekInvoiceHeader."Invoice No.");
                if lrecBeltekInvoiceLine.Find('-') then begin
                    repeat
                        lintType := 0;
                        if not lrecItem.Get(lrecBeltekInvoiceLine."Item No.") then begin
                            if not lrecResource.Get(lrecBeltekInvoiceLine."Item No.") then begin
                                lrecResourceMapping.SetRange("Alt. Resource Code", lrecBeltekInvoiceLine."Item No.");
                                if not lrecResourceMapping.Find('-') then begin
                                    lblnError := true;
                                    if ltxtError = '' then
                                        ltxtError += 'Item No. ' + lrecBeltekInvoiceLine."Item No." + ' does not exist'
                                    else
                                        ltxtError += '; Item No. ' + lrecBeltekInvoiceLine."Item No." + ' does not exist';
                                end else begin
                                    lrecResource.Get(lrecResourceMapping."Resource Code");
                                    lintType := 2;//Resource
                                end;
                            end else begin
                                lintType := 2;//Resource
                            end;
                        end else begin
                            lintType := 1; //Item
                        end;
                        if lintType = 1 then begin
                            if lrecItem."Gen. Prod. Posting Group" <> '' then begin
                                if (lrecGPPG.Get(lrecItem."Gen. Prod. Posting Group") and (lrecGPPG."QIX Prepaid")) then begin
                                    //See if there is an existing Blanket Order out there
                                    lrecBlanketLine.SetRange("Document Type", lrecBlanketLine."Document Type"::"Blanket Order");
                                    lrecBlanketLine.SetRange("Document No.");
                                    //lrecBlanketLine.SETRANGE("Sell-to Customer No.",lrecBeltekInvoiceLine."Customer No.");
                                    lrecBlanketLine.SetRange("Sell-to Customer No.", lrecCustomer."No.");
                                    lrecBlanketLine.SetRange(Type, lrecBlanketLine.Type::Item);
                                    lrecBlanketLine.SetRange("No.", lrecBeltekInvoiceLine."Item No.");
                                    lrecBlanketLine.SetFilter("Outstanding Quantity", '>=%1', lrecBeltekInvoiceLine.Quantity);
                                    if lrecBlanketLine.Find('-') then
                                        lblnOrderLine := true
                                    else
                                        lblnInvoiceLine := true;
                                end else begin
                                    lblnInvoiceLine := true;
                                end;
                            end else begin
                                lblnInvoiceLine := true;
                            end;
                        end;
                        if lintType = 2 then begin
                            if lrecResource."Gen. Prod. Posting Group" <> '' then begin
                                if (lrecGPPG.Get(lrecResource."Gen. Prod. Posting Group") and (lrecGPPG."QIX Prepaid")) then begin
                                    //See if there is an existing Blanket Order out there
                                    lrecBlanketLine.SetRange("Document Type", lrecBlanketLine."Document Type"::"Blanket Order");
                                    lrecBlanketLine.SetRange("Document No.");
                                    lrecBlanketLine.SetRange("Sell-to Customer No.", lrecCustomer."No.");
                                    lrecBlanketLine.SetRange(Type, lrecBlanketLine.Type::Resource);
                                    lrecBlanketLine.SetRange("No.", lrecResource."No.");
                                    lrecBlanketLine.SetFilter("Outstanding Quantity", '>=%1', lrecBeltekInvoiceLine.Quantity);
                                    if lrecBlanketLine.Find('-') then
                                        lblnOrderLine := true
                                    else
                                        lblnInvoiceLine := true;
                                end else begin
                                    lblnInvoiceLine := true;
                                end;
                            end else begin
                                lblnInvoiceLine := true;
                            end;
                        end;

                        //Now, if header has anything but a charge amount, flag it as an order
                        if (precBeltekInvoiceHeader."Cash Amount" <> 0) or
                           (precBeltekInvoiceHeader."Check Amount" <> 0) or
                           (precBeltekInvoiceHeader."CC Amount" <> 0) or
                           (lrecCustomer."QIX Brewery Rep" = true) then begin
                            lblnOrderLine := true;
                            lrecBeltekInvoiceLine.Type := lrecBeltekInvoiceLine.Type::"Blanket Order";
                        end else begin
                            if lblnOrderLine then
                                lrecBeltekInvoiceLine.Type := lrecBeltekInvoiceLine.Type::"Blanket Order"
                            else
                                lrecBeltekInvoiceLine.Type := lrecBeltekInvoiceLine.Type::Invoice;
                        end;
                        lrecBeltekInvoiceLine.Modify;
                    until lrecBeltekInvoiceLine.Next = 0;
                end;
                precBeltekInvoiceHeader.Invoice := not lblnOrderLine;
                precBeltekInvoiceHeader.Error := ltxtError;
                precBeltekInvoiceHeader.Modify;
            until precBeltekInvoiceHeader.Next = 0;
        end else begin
            Message('Nothing to process.');
        end;
    end;
}

