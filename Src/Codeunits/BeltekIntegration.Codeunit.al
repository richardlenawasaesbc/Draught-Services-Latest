codeunit 70015 "QIX Beltek Integration"
{
    // Need to fix process bar
    // 
    // QIX01.01.01 27/05/2015 1CF_RPA Upgraded and redesigned to NAV2015


    trigger OnRun()
    begin
        if not Confirm(gtxt0001, true) then
            Error(gconError0001);

        grecIntegrationSetup.Get();

        OpenConnection;
        //Export Routine
        ///Must go Item, Pricing, Customer. Anything after that can go in any order

        if grecIntegrationSetup."Process Item" then begin
            ProcessItem;
            ProcessDeletedItems;
        end;

        if grecIntegrationSetup."Process Pricing" then
            ProcessPricing;

        if grecIntegrationSetup."Process Customer" then begin
            ProcessCustomer;
            ProcessDeletedCustomers;
        end;

        //
        if grecIntegrationSetup."Process Customer Balance" then begin
            ProcessCustomerBalance;
        end;
        //
        if grecIntegrationSetup."Process Inventory Balance" then begin
            ProcessInventoryBalanceItems;
            ProcessInventoryBalance;
        end;

        if grecIntegrationSetup."Process Aged AR" then
            ProcessARAging;


        if grecIntegrationSetup."Process AR Invoicing" then
            ProcessARInvoices;

        if grecIntegrationSetup."Process Invoices" then
            ProcessInvoices;

        if grecIntegrationSetup."Process Orders" then
            ProcessOrders;

        if grecIntegrationSetup."Process Purchase Orders" then
            ProcessPurchaseOrders;

        if grecIntegrationSetup."Export Supplier Items" then
            ProcessSupplierItems;

        if grecIntegrationSetup."Process Load" then begin
            DeleteOldLoadHeader;
            DeleteOldLoadLine;
            ProcessLoadHeader;
            ProcessLoadDetail;
        end;

        if grecIntegrationSetup."Process Branches" then begin
            ProcessBranches;
        end;
        CloseConnection;
    end;

    var
        //gautConnection: Automation; TODO Automation
        // gautRecordset: Automation; TODO Automation
        // gautHdrRecord: Automation; TODO Automation
        gdlgWindow: Dialog;
        Text0000: Label 'Route Administrator';
        Text0001: Label '    > There was nothing to export.';
        Text0002: Label '    > There are some exceptions. Login to Route Administrator to fix.';
        Text0003: Label '    > A total of ';
        Text0004: Label ' customer(s) have been exported.';
        Text0005: Label ' items(s) have been exported.';
        Text0006: Label ' inventory balance(s) have been exported.';
        Text0007: Label 'Route Administrator Integration completed successfully';
        gtxtSelectStatement: Text[200];
        grecIntegrationSetup: Record "QIX Integration Setup";
        gtxtMessage: array[10] of Text[250];
        LatestCustLedgerEntry: Record "Cust. Ledger Entry";
        I: Integer;
        CustLedgerEntry: array[5] of Record "Cust. Ledger Entry";
        PeriodStart: Date;
        PeriodEnd: Date;
        AgingPeriod: DateFormula;
        Text0008: Label ' customer AR Aging(s) have been exported.';
        gintARAging: Integer;
        grecIntSetup: Record "QIX Integration Setup";
        gtxt0001: Label 'This will upload data from Navision to Route Administrator. Proceed?';
        gconError0001: Label 'Process aborted.';
        grecTempSalesLine: Record "Sales Line" temporary;
        gintTotalCount: Integer;
        gintCount: Integer;

    procedure OpenConnection()
    begin
        // OpenDialg Box
        /*
        gdlgWindow.OPEN('#1##################################\' +
                        'Customer.... @2@@@@@@@@@@@@@@@@@@@@@\' +
                        'Item.........@3@@@@@@@@@@@@@@@@@@@@@\' +
                        'Inventory Balance.@4@@@@@@@@@@@@@@@@\' +
                        'Aged AR .....@5@@@@@@@@@@@@@@@@@@@@@');
        */
        gdlgWindow.Open('#1##################################\' +
                        'Record Type.... #2#####################\' +
                        'Record Progress.@3@@@@@@@@@@@@@@@@@@@@@');


        gdlgWindow.Update(1, 'Open Route Administrator Connection ....');

        // Get the Integration setup
        grecIntegrationSetup.Get;

        // Check that Connection info is entered
        grecIntegrationSetup.TestField("Server Name");
        grecIntegrationSetup.TestField("Database Name");
        grecIntegrationSetup.TestField("User ID");
        if grecIntegrationSetup."Process Customer" then
            grecIntegrationSetup.TestField("Remit-To Code");

        // Initialize the global automation variables
        // Clear(gautConnection); TODO Automation
        // Clear(gautRecordset); TODO Automation
        // Clear(gautHdrRecord); TODO Automation
        // Create(gautConnection, true, true); TODO Automation
        // Create(gautRecordset, true, true); TODO Automation
        // Create(gautHdrRecord, true, true); TODO Automation
        // Open the ADO connection
        // gautConnection.ConnectionString('Provider=SQLOLEDB.1' +
        //                                 ';uid=' + grecIntegrationSetup."User ID" +
        //                                 ';pwd=' + grecIntegrationSetup.Password +
        //                                 ';Persist Security Info=False' +
        //                                 ';Initial Catalog=' + grecIntegrationSetup."Database Name" +
        //                                 ';Data Source=' + grecIntegrationSetup."Server Name"); TODO Automation

        // gautConnection.Open; TODO Automation
        // gautConnection.BeginTrans; TODO Automation

    end;

    procedure CloseConnection()
    begin
        // gautConnection.CommitTrans; TODO Automation

        gtxtMessage[1] := Text0000;
        gtxtMessage[2] := Text0007;


        CompressArray(gtxtMessage);

        Message('%1\=====================================\\%2', gtxtMessage[1], gtxtMessage[2]);
        ClearAll;
    end;

    procedure ProcessCustomer()
    var
        lrecCustomer: Record Customer;
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecCustomer.SetCurrentKey("Search Name", "QIX Processed");
        lrecCustomer.SetFilter("Search Name", '<>%1', '');
        lrecCustomer.SetFilter("QIX Processed", '%1', false);
        if lrecCustomer.Find('-') then begin
            gintTotalCount := lrecCustomer.Count;
            gintCount := 0;
            repeat
                UpdateCustomer(lrecCustomer);
            until lrecCustomer.Next = 0;
            //UNTIL (gintCount = 300) OR (lrecCustomer.NEXT = 0);
            UpdateImportStatus('Customers-Import');
        end;
    end;

    procedure ProcessDeletedCustomers()
    var
        lrecBeltekDeletedObjects: Record "QIX BelTek Deleted Objects";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecBeltekDeletedObjects.SetRange("Table ID", DATABASE::Customer);
        if not lrecBeltekDeletedObjects.IsEmpty then begin
            lrecBeltekDeletedObjects.Find('-');
            gintTotalCount := lrecBeltekDeletedObjects.Count;
            gintCount := 0;
            repeat
                UpdateCustomerDelete(lrecBeltekDeletedObjects."No.");
            until lrecBeltekDeletedObjects.Next = 0;
        end;
        lrecBeltekDeletedObjects.DeleteAll;
    end;

    procedure ProcessItem()
    var
        lrecItem: Record Item;
        lrecResource: Record Resource;
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecItem.SetCurrentKey("QIX Processed");
        lrecItem.SetFilter("QIX Processed", '%1', false);
        if lrecItem.Find('-') then begin
            gintTotalCount := lrecItem.Count;
            gintCount := 0;
            repeat
                UpdateItem(lrecItem);
            until lrecItem.Next = 0;
            UpdateImportStatus('Items');
        end;

        Clear(gintTotalCount);
        Clear(gintCount);

        lrecResource.SetCurrentKey("QIX Processed");
        lrecResource.SetFilter("QIX Processed", '%1', false);
        if lrecResource.Find('-') then begin
            gintTotalCount := lrecResource.Count;
            gintCount := 0;
            repeat
                UpdateResource(lrecResource);
            until lrecResource.Next = 0;
            UpdateImportStatus('Items');
        end;
    end;

    procedure ProcessDeletedItems()
    var
        lrecBeltekDeletedObjects: Record "QIX BelTek Deleted Objects";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecBeltekDeletedObjects.SetFilter("Table ID", '%1|%2', DATABASE::Item, DATABASE::Resource);
        if not lrecBeltekDeletedObjects.IsEmpty then begin
            lrecBeltekDeletedObjects.Find('-');
            gintTotalCount := lrecBeltekDeletedObjects.Count;
            gintCount := 0;
            repeat
                UpdateItemDelete(lrecBeltekDeletedObjects."No.");
            until lrecBeltekDeletedObjects.Next = 0;
        end;
        lrecBeltekDeletedObjects.DeleteAll;
    end;

    procedure ProcessInventoryBalanceItems()
    var
        lrecItem: Record Item;
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        if grecIntegrationSetup."Main Warehouse" <> '' then begin
            if lrecItem.Find('-') then begin
                repeat
                    UpdateInventoryBalanceItems(lrecItem."No.",
                                             grecIntegrationSetup."Main Warehouse");
                until lrecItem.Next = 0;
            end;
        end;
    end;

    procedure ProcessInventoryBalance()
    var
        lrecItem: Record Item;
        lrecItemLedgerEntry: Record "Item Ledger Entry";
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        if grecIntegrationSetup."Main Warehouse" <> '' then begin
            if lrecItem.Find('-') then begin
                gintTotalCount := lrecItem.Count;
                gintCount := 0;
                repeat
                    lrecItem.SetFilter("Location Filter", grecIntegrationSetup."Main Warehouse");

                    lrecItem.CalcFields(Inventory);
                    lrecItem.CalcFields("Qty. on Sales Order");

                    if (lrecItem.Inventory - lrecItem."Qty. on Sales Order") > 0 then begin
                        UpdateInventoryBalance(lrecItem."No.",
                                               grecIntegrationSetup."Main Warehouse",
                                               (lrecItem.Inventory - lrecItem."Qty. on Sales Order"));
                    end;

                until lrecItem.Next = 0;
            end;
            UpdateImportStatus('Inventory Balance');
        end;
    end;

    procedure ProcessARAging()
    var
        lrecCustomer: Record Customer;
        CustLedgerEntry2: Record "Cust. Ledger Entry";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        if Format(grecIntegrationSetup."Aged AR Date Calc.") = '' then
            exit;

        //Initialize Record Variables
        LatestCustLedgerEntry.Reset;
        LatestCustLedgerEntry.SetCurrentKey("Document Type", "Customer No.", "Posting Date");
        LatestCustLedgerEntry.SetRange("Document Type", LatestCustLedgerEntry."Document Type"::Payment);
        for I := 1 to ArrayLen(CustLedgerEntry) do begin
            CustLedgerEntry[I].Reset;
            CustLedgerEntry[I].SetCurrentKey("Customer No.", Open, Positive, "Due Date");
            CustLedgerEntry[I].SetRange(Open, true);
        end;

        lrecCustomer.SetCurrentKey("Search Name");
        lrecCustomer.SetFilter("Search Name", '<>%1', '');
        if lrecCustomer.Find('-') then begin
            gintTotalCount := lrecCustomer.Count;
            gintCount := 0;
            repeat
                //
                gintCount += 1;
                gdlgWindow.Update(2, 'AR Aging...');
                gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);
                //

                //Change the Customer Filters
                LatestCustLedgerEntry.SetRange("Customer No.", lrecCustomer."No.");
                for I := 1 to ArrayLen(CustLedgerEntry) do
                    CustLedgerEntry[I].SetRange("Customer No.", lrecCustomer."No.");

                //Find the Latest Payment
                if not LatestCustLedgerEntry.Find('+') then
                    LatestCustLedgerEntry.Init;
                LatestCustLedgerEntry.CalcFields("Amount (LCY)");

                //Calculate the Entire Aging (four Periods)
                for I := 1 to ArrayLen(CustLedgerEntry) do begin
                    case I of
                        1:
                            begin
                                PeriodEnd := 0D;
                                PeriodStart := WorkDate;
                            end;
                        ArrayLen(CustLedgerEntry):
                            begin
                                PeriodEnd := PeriodStart - 1;
                                PeriodStart := 0D;
                            end;
                        else begin
                                PeriodEnd := PeriodStart - 1;
                                PeriodStart := CalcDate(grecIntegrationSetup."Aged AR Date Calc.", PeriodStart);
                            end;
                    end;

                    //Calculate the Aged Balance for a particular Date Range
                    if PeriodEnd = 0D then
                        CustLedgerEntry[I].SetFilter("Due Date", '%1..', PeriodStart)
                    else
                        CustLedgerEntry[I].SetRange("Due Date", PeriodStart, PeriodEnd);

                    CustLedgerEntry2.Copy(CustLedgerEntry[I]);
                    CustLedgerEntry[I]."Remaining Amt. (LCY)" := 0;
                    if CustLedgerEntry2.Find('-') then
                        repeat
                            CustLedgerEntry2.CalcFields("Remaining Amt. (LCY)");
                            CustLedgerEntry[I]."Remaining Amt. (LCY)" :=
                            CustLedgerEntry[I]."Remaining Amt. (LCY)" + CustLedgerEntry2."Remaining Amt. (LCY)";
                        until CustLedgerEntry2.Next = 0;
                end;
                if (CustLedgerEntry[1]."Remaining Amt. (LCY)" <> 0) or
                   (CustLedgerEntry[2]."Remaining Amt. (LCY)" <> 0) or
                   (CustLedgerEntry[3]."Remaining Amt. (LCY)" <> 0) or
                   (CustLedgerEntry[4]."Remaining Amt. (LCY)" <> 0) or
                   (CustLedgerEntry[5]."Remaining Amt. (LCY)" <> 0) then begin
                    UpdateARAging(lrecCustomer, CustLedgerEntry[1]."Remaining Amt. (LCY)", CustLedgerEntry[2]."Remaining Amt. (LCY)",
                                               CustLedgerEntry[3]."Remaining Amt. (LCY)", CustLedgerEntry[4]."Remaining Amt. (LCY)");
                end;
            until lrecCustomer.Next = 0;
            UpdateImportStatus('AR Aging');
        end;
    end;

    procedure ProcessPricing()
    var
        lrecBeltekPriceMapping: Record "QIX Beltek Price Sched. Map.";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        if lrecBeltekPriceMapping.Find('-') then begin
            UpdatePricing;
            UpdatePricingDetail;
            UpdateImportStatus('Pricing Schedule');
        end;
    end;

    procedure ProcessARInvoices()
    var
        lrecSalesInvHeader: Record "Sales Invoice Header";
        lrecCustLedgEntries: Record "Cust. Ledger Entry";
        lblnRecordImported: Boolean;
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lblnRecordImported := false;
        if lrecSalesInvHeader.Find('-') then begin
            gintTotalCount := lrecSalesInvHeader.Count;
            repeat
                //
                gintCount += 1;
                gdlgWindow.Update(2, 'AR Invoices...');
                gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);
                //
                lrecCustLedgEntries.SetCurrentKey("Document No.", "Document Type", "Customer No.");
                lrecCustLedgEntries.SetRange("Document No.", lrecSalesInvHeader."No.");
                lrecCustLedgEntries.SetRange("Document Type");
                lrecCustLedgEntries.SetRange("Customer No.", lrecSalesInvHeader."Bill-to Customer No.");
                if lrecCustLedgEntries.Find('-') then begin
                    lrecCustLedgEntries.CalcFields("Remaining Amount");
                    if lrecCustLedgEntries."Remaining Amount" <> 0 then begin
                        lblnRecordImported := true;
                        UpdateARInvoices(lrecSalesInvHeader, lrecCustLedgEntries."Remaining Amount");
                    end;
                end;
            until lrecSalesInvHeader.Next = 0;
        end;
        if lblnRecordImported then
            UpdateImportStatus('AR Invoices');
    end;

    procedure ProcessInvoices()
    var
        lrecSalesHeader: Record "Sales Header";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        //Only Need Non-Beltek Invoices
        //So need to ensure that Invoices Created from Beltek have the Processed Flag turned on
        lrecSalesHeader.SetCurrentKey("Document Type", "QIX Processed");
        lrecSalesHeader.SetRange("Document Type", lrecSalesHeader."Document Type"::Invoice);
        lrecSalesHeader.SetRange("QIX Processed", false);
        if lrecSalesHeader.Find('-') then begin
            gintTotalCount := lrecSalesHeader.Count;
            repeat
                UpdateInvoices(lrecSalesHeader);
            until lrecSalesHeader.Next = 0;
            UpdateImportStatus('Invoices-Import');
        end;
    end;

    procedure ProcessOrders()
    var
        lrecSalesHeader: Record "Sales Header";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecSalesHeader.SetCurrentKey("Document Type", "QIX Processed");
        lrecSalesHeader.SetRange("Document Type", lrecSalesHeader."Document Type"::Order);
        lrecSalesHeader.SetRange("QIX Processed", false);
        if lrecSalesHeader.Find('-') then begin
            gintTotalCount := lrecSalesHeader.Count;
            repeat
                UpdateOrders(lrecSalesHeader);
            until lrecSalesHeader.Next = 0;
            UpdateImportStatus('Orders-Import');
        end;
    end;

    procedure ProcessPurchaseOrders()
    var
        lrecPurchaseHeader: Record "Purchase Header";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecPurchaseHeader.SetCurrentKey("Document Type", "QIX Processed");
        lrecPurchaseHeader.SetRange("Document Type", lrecPurchaseHeader."Document Type"::Order);
        lrecPurchaseHeader.SetRange("QIX Processed", false);
        if lrecPurchaseHeader.Find('-') then begin
            repeat
                gintTotalCount := lrecPurchaseHeader.Count;
                gintCount := 0;
                UpdatePurchaseOrders(lrecPurchaseHeader);
            until lrecPurchaseHeader.Next = 0;
            UpdateImportStatus('Purchase Orders-Import');
        end;
    end;

    procedure UpdateCustomer(precCustomer: Record Customer)
    var
        ltxtFields: array[7] of Text[30];
        ltxtValues: array[7] of Text[30];
        i: Integer;
        lrecPaymentMapping: Record "QIX BelTek Payment Terms Map.";
        lrecTaxMapping: Record "QIX BelTek Tax Code Mapping";
        ldecBalanceDue: Decimal;
        lrecSalespersonMapping: Record "QIX BelTek Salesperson Mapping";
        // lautRecordset: Automation; TODO Automation
        ltxtSelectStatement: Text[200];
        lrecPriceScheduleMapping: Record "QIX Beltek Price Sched. Map.";
        lrecCommentLine: Record "Comment Line";
        ltxtComment: Text[1024];
        ltxtCurrComment: Text[80];
        ltxtComment2: Text[512];
        lrecCustLedgEntry: Record "Cust. Ledger Entry";
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lrecBillToCust: Record Customer;
    begin
        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gintCount += 1;
        gdlgWindow.Update(2, 'Customer...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        //precCustomer.CALCFIELDS("Balance Due (LCY)");

        gtxtSelectStatement := 'SELECT * FROM To_BTCustomer WHERE CustomerNo = ''' +
                                Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8)) + '''';
        // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew; 
        //     gautRecordset.Fields.Item('CustomerNo').Value := Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8));
        // end; TODO Automation

        //Direct Data Transfer
        // gautRecordset.Fields.Item('Name').Value := CopyStr(precCustomer.Name, 1, 30); TODO Automation
        // gautRecordset.Fields.Item('Address1').Value := CopyStr(precCustomer.Address, 1, 30); 
        // gautRecordset.Fields.Item('Address2').Value := CopyStr(precCustomer."Search Name", 1, 30); 
        // gautRecordset.Fields.Item('City').Value := precCustomer.City; 
        // gautRecordset.Fields.Item('State').Value := precCustomer.County;
        // gautRecordset.Fields.Item('Country').Value := precCustomer."Country/Region Code";
        // gautRecordset.Fields.Item('ZipCode').Value := precCustomer."Post Code";
        // gautRecordset.Fields.Item('Phone').Value := precCustomer."Phone No.";
        // gautRecordset.Fields.Item('Email').Value := precCustomer."E-Mail";
        // gautRecordset.Fields.Item('ContactName').Value := CopyStr(precCustomer.Contact, 1, 20);
        //gautRecordset.Fields.Item('ARBalance').Value         := precCustomer."Balance Due (LCY)";
        // gautRecordset.Fields.Item('CreditLimit').Value := precCustomer."Credit Limit (LCY)";
        // gautRecordset.Fields.Item('AllowDebit').Value := 'F';
        // gautRecordset.Fields.Item('AllowCash').Value := 'T';
        // gautRecordset.Fields.Item('InvoiceOrder').Value := 'C';
        // gautRecordset.Fields.Item('SplitInvoice').Value := 'T';
        // gautRecordset.Fields.Item('AllowPreorder').Value := 'T';
        //This stays the same
        // gautRecordset.Fields.Item('AccountingNo').Value := Format(CopyStr(precCustomer."No.", 1, 8)); TODO Automation
        // gautRecordset.Fields.Item('InvoiceLanguage').Value := 'E';
        // gautRecordset.Fields.Item('NumberOfCopies').Value := '1';
        // gautRecordset.Fields.Item('DateModified').Value := precCustomer."Last Date Modified";
        // gautRecordset.Fields.Item('AccountingFlag').Value := 'F';
        // gautRecordset.Fields.Item('RemitTo').Value := Format(grecIntegrationSetup."Remit-To Code"); TODO Automation

        //IF (precCustomer."Cash Only") OR (precCustomer.Blocked <> precCustomer.Blocked::" ") THEN BEGIN
        // if (precCustomer.Blocked <> precCustomer.Blocked::" ") then begin
        //     gautRecordset.Fields.Item('AllowCheck').Value := 'F';
        //     gautRecordset.Fields.Item('AllowCharge').Value := 'F';
        //     gautRecordset.Fields.Item('AllowCreditCard').Value := 'F';
        // end else begin
        //     gautRecordset.Fields.Item('AllowCheck').Value := 'T';
        //     gautRecordset.Fields.Item('AllowCharge').Value := 'T';
        //     gautRecordset.Fields.Item('AllowCreditCard').Value := 'T';

        // end; TODO Automation

        //Mapping Tables and Routines
        if precCustomer."Bill-to Customer No." <> '' then begin
            // if lrecBillToCust.Get(precCustomer."Bill-to Customer No.") then
            //     gautRecordset.Fields.Item('BillTo').Value := Format(CopyStr(lrecBillToCust."Search Name", 1, 8)); TODO Automation
        end else begin
            // gautRecordset.Fields.Item('BillTo').Value := Format(CopyStr(precCustomer."Search Name", 1, 8)); TODO Automation
        end;

        if precCustomer."Payment Terms Code" <> '' then
            if lrecPaymentMapping.Get(precCustomer."Payment Terms Code") then
                // gautRecordset.Fields.Item('TermsCode').Value := lrecPaymentMapping."Route Administrator Terms Code"; TODO Automation

                // if precCustomer."Tax Area Code" <> '' then begin
                // if lrecTaxMapping.Get(precCustomer."Tax Area Code") then
                // gautRecordset.Fields.Item('TaxCode').Value := lrecTaxMapping."Route Administrator Tax Code" 
                //     else
                //         gautRecordset.Fields.Item('TaxCode').Value := '';
                // end else begin
                //     gautRecordset.Fields.Item('TaxCode').Value := '';
                // end; TODO Automation

                if precCustomer."Salesperson Code" <> '' then
                    //if lrecSalespersonMapping.Get(precCustomer."Salesperson Code") then begin
                    // gautRecordset.Fields.Item('SalesRepNo').Value := lrecSalespersonMapping."Route Admin. Salesperson Code"; TODO Automation
                    if lrecSalespersonMapping."Route Admin. Branch Code" <> '' then
                        // gautRecordset.Fields.Item('PrimaryBranch').Value := lrecSalespersonMapping."Route Admin. Branch Code"; TODO Automation
                        //end;

                        //Fields that need to be developed by Axentia
                        //Need to map this to Customer Price Group
                        // if precCustomer."Customer Price Group" <> '' then begin
                        //     if lrecPriceScheduleMapping.Get(0, precCustomer."Customer Price Group") then begin
                        //         gautRecordset.Fields.Item('PriceSchedule').Value := lrecPriceScheduleMapping."Route Admin. Price Schedule";
                        //     end else begin
                        //         gautRecordset.Fields.Item('PriceSchedule').Value := '1';
                        //     end;
                        // end else begin
                        //     gautRecordset.Fields.Item('PriceSchedule').Value := '1';
                        // end; TODO Automation

                        //'LastVisit'
                        //'LastVisitAmt'
                        lrecCustLedgEntry.SetCurrentKey("Document Type", "Customer No.", "Posting Date", "Currency Code");
        lrecCustLedgEntry.SetRange("Document Type", lrecCustLedgEntry."Document Type"::Payment);
        lrecCustLedgEntry.SetRange("Customer No.", precCustomer."No.");
        lrecCustLedgEntry.SetRange("Posting Date");
        lrecCustLedgEntry.SetRange("Currency Code");
        if lrecCustLedgEntry.Find('+') then begin
            lrecCustLedgEntry.CalcFields("Amount (LCY)");
            // gautRecordset.Fields.Item('LastPayment').Value := -lrecCustLedgEntry."Amount (LCY)"; TODO Automation
            // gautRecordset.Fields.Item('LastPaymentDate').Value := lrecCustLedgEntry."Posting Date"; TODO Automation
        end;

        //'Comments'   //Get most recent comments, limit of 512
        lrecCommentLine.SetRange("Table Name", lrecCommentLine."Table Name"::Customer);
        lrecCommentLine.SetRange("No.", precCustomer."No.");
        if lrecCommentLine.Find('+') then begin
            repeat
                ltxtCurrComment := lrecCommentLine.Comment;
                ltxtComment := ltxtCurrComment + ' ' + ltxtComment;
            until (lrecCommentLine.Next(-1) = 0) or (StrLen(ltxtComment) >= 512);

            if StrLen(ltxtComment) > 512 then
                ltxtComment2 := CopyStr(ltxtComment, (StrLen(ltxtComment) - 512), 512)
            else
                ltxtComment2 := ltxtComment;
            // gautRecordset.Fields.Item('Comments').Value := Format(ltxtComment2); TODO Automation
        end;

        //Fields to Get from BTCustomer
        // Create(lautRecordset, true, true); TODO Automation
        ltxtSelectStatement := 'SELECT * FROM BTCustomer WHERE CustomerNo = ''' +
                                Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8)) + '''';
        // lautRecordset.Open(ltxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if not (lautRecordset.BOF and lautRecordset.EOF) then begin
        //     gautRecordset.Fields.Item('DisplayPricing').Value := lautRecordset.Fields.Item('DisplayPricing').Value;
        //     gautRecordset.Fields.Item('PONumber').Value := lautRecordset.Fields.Item('PONumber').Value;
        //     gautRecordset.Fields.Item('PORequired').Value := lautRecordset.Fields.Item('PORequired').Value;
        //     gautRecordset.Fields.Item('SellOnlyInList').Value := lautRecordset.Fields.Item('SellOnlyInList').Value;
        //     //gautRecordset.Fields.Item('PrimaryBranch').Value :=  lautRecordset.Fields.Item('PrimaryBranch').Value ;
        //     gautRecordset.Fields.Item('Password').Value := lautRecordset.Fields.Item('Password').Value;
        //     gautRecordset.Fields.Item('PromptForPO').Value := lautRecordset.Fields.Item('PromptForPO').Value;
        // end; TODO Automation
        // lautRecordset.Close; TODO Automation
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation

        precCustomer."QIX Processed" := true;
        precCustomer.Modify;

        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateCustomerDelete(pcdeNo: Code[20])
    var
        lrecCustomer: Record Customer;
    begin
        //gtxtSelectStatement := 'SELECT * FROM To_BTCustomer WHERE CustomerNo = '''+ FORMAT(COPYSTR(pcdeNo,1,8))+'''' ;
        gintCount += 1;
        gdlgWindow.Update(2, 'Deleted Customers...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        if lrecCustomer.Get(pcdeNo) then begin
            gtxtSelectStatement := 'SELECT * FROM To_BTCustomer WHERE CustomerNo = ''' +
                                    Format(CopyStr(DelChr(lrecCustomer."Search Name", '=', ''''), 1, 8)) + '''';

            // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation
            // if (gautRecordset.BOF and gautRecordset.EOF) then begin
            //     gautRecordset.AddNew;
            //     //gautRecordset.Fields.Item('CustomerNo').Value := FORMAT(COPYSTR(pcdeNo,1,8));
            //     gautRecordset.Fields.Item('CustomerNo').Value := Format(CopyStr(DelChr(lrecCustomer."Search Name", '=', ''''), 1, 8));
            // end; TODO Automation

            // gautRecordset.Fields.Item('Deleted').Value := 'T'; TODO Automation
            // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
            // gautRecordset.Update; TODO Automation

            // gautRecordset.Close; TODO Automation
        end;
    end;

    procedure UpdateItem(precItem: Record Item)
    var
        lrecUOMMapping: Record "QIX BelTek UOM Mapping";
        lrecCatCodeMapping: Record "QIX Beltek Category Code Map.";
        lrecCommentLine: Record "Comment Line";
        ltxtComment: Text[1024];
        ltxtCurrComment: Text[80];
        ltxtComment2: Text[512];
    begin
        gintCount += 1;
        //gdlgWindow.UPDATE(3,ROUND(gintItem/gintTotalItems)*10000);
        gdlgWindow.Update(2, 'Items...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        gtxtSelectStatement := 'SELECT * FROM To_BTItem WHERE ItemNo = ''' + Format(CopyStr(precItem."No.", 1, 15)) + '''';
        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(precItem."No.", 1, 15));
        // end; TODO Automation

        // gautRecordset.Fields.Item('AccountingItemNo').Value := Format(CopyStr(precItem."No.", 1, 15)); TODO Automation
        // gautRecordset.Fields.Item('HandHeldDesc').Value := Format(CopyStr(precItem.Description, 1, 20)); 
        // gautRecordset.Fields.Item('Description').Value := precItem.Description; 
        // gautRecordset.Fields.Item('PerCode').Value := Format('1'); 
        // gautRecordset.Fields.Item('DecimalPlaces').Value := Format('2'); TODO Automation
        //Actually this is cost
        //Change 060408 - Sandi no longer wants this in the handheld
        //gautRecordset.Fields.Item('UnitPrice').Value           := FORMAT(precItem."Unit Cost");
        // gautRecordset.Fields.Item('UnitPrice').Value := 0; TODO Automation

        // gautRecordset.Fields.Item('ChangePrice').Value := 'T';
        // gautRecordset.Fields.Item('Taxable1').Value := 'T';
        // gautRecordset.Fields.Item('Taxable2').Value := 'T';
        // gautRecordset.Fields.Item('Taxable3').Value := 'T';
        // gautRecordset.Fields.Item('PartialQty').Value := 'F';
        // gautRecordset.Fields.Item('AllowFree').Value := 'T';
        // gautRecordset.Fields.Item('RemitFlag').Value := 'O';
        // gautRecordset.Fields.Item('RemitTo').Value := '1';
        // gautRecordset.Fields.Item('LongItemDescription').Value := precItem.Description + ' ' + CopyStr(precItem."Description 2", 1, 19);
        // gautRecordset.Fields.Item('FlexField1').Value := precItem."Product Group Code";
        // gautRecordset.Fields.Item('RemitTo').Value := Format(grecIntegrationSetup."Remit-To Code"); TODO Automation

        if precItem."QIX Retired" then begin
            // gautRecordset.Fields.Item('Retired').Value := 'T'; TODO Automation
            // gautRecordset.Fields.Item('RetiredDate').Value := Today; TODO Automation
        end;

        if lrecCatCodeMapping.Get(lrecCatCodeMapping.Type::Item, precItem."Item Category Code") then
            // gautRecordset.Fields.Item('ProductGroupNo').Value := lrecCatCodeMapping."Route Admin. Category Code"; TODO Automation

        if precItem."Base Unit of Measure" <> '' then begin
                // gautRecordset.Fields.Item('AccountingUOM').Value := precItem."Base Unit of Measure"; TODO Automation
                // if lrecUOMMapping.Get(precItem."Base Unit of Measure") then begin
                // gautRecordset.Fields.Item('UnitUOM').Value := lrecUOMMapping."Route Administrator UOM Code"; TODO Automation
                // end else begin
                // gautRecordset.Fields.Item('UnitUOM').Value := ''; TODO Automation
                // gautRecordset.Fields.Item('AccountingUOM').Value := ''; TODO Automation
                //     end;
                // end else begin
                // gautRecordset.Fields.Item('UnitUOM').Value := ''; TODO Automation
                // gautRecordset.Fields.Item('AccountingUOM').Value := ''; TODO Automation
            end;

        //Comments
        lrecCommentLine.SetRange("Table Name", lrecCommentLine."Table Name"::Item);
        lrecCommentLine.SetRange("No.", precItem."No.");
        if lrecCommentLine.Find('+') then begin
            repeat
                ltxtCurrComment := lrecCommentLine.Comment;
                ltxtComment := ltxtCurrComment + ' ' + ltxtComment;
            until (lrecCommentLine.Next(-1) = 0) or (StrLen(ltxtComment) >= 512);

            if StrLen(ltxtComment) > 512 then
                ltxtComment2 := CopyStr(ltxtComment, (StrLen(ltxtComment) - 512), 512)
            else
                ltxtComment2 := ltxtComment;
            // gautRecordset.Fields.Item('Comments').Value := Format(ltxtComment2); TODO Automation
        end;

        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation

        precItem."QIX Processed" := true;
        precItem.Modify;

        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateItemDelete(pcdeNo: Code[20])
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Deleted Items...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        gtxtSelectStatement := 'SELECT * FROM To_BTItem WHERE ItemNo = ''' + Format(CopyStr(pcdeNo, 1, 15)) + '''';
        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(pcdeNo, 1, 15));
        // end; TODO Automation

        // gautRecordset.Fields.Item('Deleted').Value := 'T'; TODO Automation
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateInventoryBalanceItems(pcdeItemNo: Code[20]; pcdeLocation: Code[3])
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
    begin
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gtxtSelectStatement := 'SELECT * FROM To_BTInventoryBalance WHERE WarehouseNo = ''' + pcdeLocation +
          ''' AND ItemNo = ''' + Format(CopyStr(pcdeItemNo, 1, 15)) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod);
        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('Type').Value := 'A';
        //     gautRecordset.Fields.Item('WarehouseNo').Value := pcdeLocation;
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(pcdeItemNo, 1, 15));
        // end; TODO Automation
        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateInventoryBalance(pcdeItemNo: Code[20]; pcdeLocation: Code[3]; pdecQtyOnHand: Decimal)
    var
        lrecLocation: Record Location;
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
        lcdeLocation: Code[6];
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Inventory Balance...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        gtxtSelectStatement := 'SELECT * FROM To_BTInventoryBalance WHERE WarehouseNo = ''' + pcdeLocation +
          ''' AND ItemNo = ''' + Format(CopyStr(pcdeItemNo, 1, 15)) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation
        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('Type').Value := 'A';
        //     gautRecordset.Fields.Item('WarehouseNo').Value := pcdeLocation;
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(pcdeItemNo, 1, 15));
        // end; TODO Automation
        // gautRecordset.Fields.Item('UnitQty').Value := pdecQtyOnHand; TODO Automation
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation
        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateARAging(precCustomer: Record Customer; pdecAmt1: Decimal; pdecAmt2: Decimal; pdecAmt3: Decimal; pdecAmt4: Decimal)
    begin
        /*
        gintCount += 1;
        gdlgWindow.UPDATE(2,'AR Aging...');
        gdlgWindow.UPDATE(3,ROUND(gintCount/gintTotalCount)*10000);
        */

        gtxtSelectStatement := 'SELECT * FROM To_BTARAging WHERE CustomerNo = ''' + Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8)) + '''';
        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('CustomerNo').Value := Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8));
        // end; TODO Automation
        // gautRecordset.Fields.Item('QtyUpTo30Days').Value := Format(pdecAmt1); 
        // gautRecordset.Fields.Item('Qty31To60Days').Value := Format(pdecAmt2);
        // gautRecordset.Fields.Item('Qty61To90Days').Value := Format(pdecAmt3);
        // gautRecordset.Fields.Item('QtyMoreThan91Days').Value := Format(pdecAmt4);
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U';
        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation

    end;

    procedure UpdateResource(precResource: Record Resource)
    var
        lrecUOMMapping: Record "QIX BelTek UOM Mapping";
        lrecCatCodeMapping: Record "QIX Beltek Category Code Map.";
        lrecCommentLine: Record "Comment Line";
        ltxtComment: Text[1024];
        ltxtCurrComment: Text[80];
        ltxtComment2: Text[512];
        lrecResourceMapping: Record "QIX Beltek Resource Mapping";
    begin
        //possibly need to loop through resources more than once.
        gintCount += 1;
        gdlgWindow.Update(2, 'Resources...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        lrecResourceMapping.SetRange(lrecResourceMapping."Resource Code", precResource."No.");
        if lrecResourceMapping.Find('-') then begin
            repeat
                gtxtSelectStatement := 'SELECT * FROM To_BTItem WHERE ItemNo = '''
                                       + Format(CopyStr(lrecResourceMapping."Alt. Resource Code", 1, 15)) + '''';
                // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

                // if (gautRecordset.BOF and gautRecordset.EOF) then begin
                //     gautRecordset.AddNew;
                //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(lrecResourceMapping."Alt. Resource Code", 1, 15));
                // end; TODO Automation

                // gautRecordset.Fields.Item('AccountingItemNo').Value := Format(CopyStr(lrecResourceMapping."Alt. Resource Code", 1, 15)); TODO Automation
                // gautRecordset.Fields.Item('HandHeldDesc').Value := Format(CopyStr(precResource.Name, 1, 20));
                // gautRecordset.Fields.Item('Description').Value := precResource.Name;
                // gautRecordset.Fields.Item('PerCode').Value := Format('1');
                // gautRecordset.Fields.Item('DecimalPlaces').Value := Format('2');
                // gautRecordset.Fields.Item('UnitPrice').Value := Format(precResource."Unit Price");
                // gautRecordset.Fields.Item('ChangePrice').Value := 'T';
                // gautRecordset.Fields.Item('Taxable1').Value := 'T';
                // gautRecordset.Fields.Item('Taxable2').Value := 'T';
                // gautRecordset.Fields.Item('Taxable3').Value := 'T';
                // gautRecordset.Fields.Item('PartialQty').Value := 'T';
                // gautRecordset.Fields.Item('AllowFree').Value := 'T';
                // gautRecordset.Fields.Item('RemitFlag').Value := 'O';
                // gautRecordset.Fields.Item('LongItemDescription').Value := precResource.Name + ' ' + CopyStr(precResource."Name 2", 1, 19);
                // gautRecordset.Fields.Item('Service').Value := 'T';
                // gautRecordset.Fields.Item('RemitTo').Value := Format(grecIntegrationSetup."Remit-To Code"); TODO Automation

                if precResource.Blocked then begin
                    // gautRecordset.Fields.Item('Retired').Value := 'T'; TODO Automation
                    // gautRecordset.Fields.Item('RetiredDate').Value := Today; TODO Automation
                end;

                if lrecCatCodeMapping.Get(lrecCatCodeMapping.Type::Resource, precResource."Resource Group No.") then
                    // gautRecordset.Fields.Item('ProductGroupNo').Value := lrecCatCodeMapping."Route Admin. Category Code"; TODO Automation

                if precResource."Base Unit of Measure" <> '' then begin
                        // gautRecordset.Fields.Item('AccountingUOM').Value := precResource."Base Unit of Measure"; TODO Automation
                        // if lrecUOMMapping.Get(precResource."Base Unit of Measure") then begin
                        // gautRecordset.Fields.Item('UnitUOM').Value := lrecUOMMapping."Route Administrator UOM Code"; TODO Automation
                        // end else begin
                        // gautRecordset.Fields.Item('UnitUOM').Value := ''; TODO Automation
                        // gautRecordset.Fields.Item('AccountingUOM').Value := ''; TODO Automation
                        //     end;
                        // end else begin
                        // gautRecordset.Fields.Item('UnitUOM').Value := ''; TODO Automation
                        // gautRecordset.Fields.Item('AccountingUOM').Value := ''; TODO Automation
                    end;

                //Comments
                lrecCommentLine.SetRange("Table Name", lrecCommentLine."Table Name"::Resource);
                lrecCommentLine.SetRange("No.", precResource."No.");
                if lrecCommentLine.Find('+') then begin
                    repeat
                        ltxtCurrComment := lrecCommentLine.Comment;
                        ltxtComment := ltxtCurrComment + ' ' + ltxtComment;
                    until (lrecCommentLine.Next(-1) = 0) or (StrLen(ltxtComment) >= 512);

                    if StrLen(ltxtComment) > 512 then
                        ltxtComment2 := CopyStr(ltxtComment, (StrLen(ltxtComment) - 512), 512)
                    else
                        ltxtComment2 := ltxtComment;
                    // gautRecordset.Fields.Item('Comments').Value := Format(ltxtComment2); TODO Automation
                end;

            // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
            // gautRecordset.Update; TODO Automation

            // gautRecordset.Close; TODO Automation
            until lrecResourceMapping.Next = 0;
        end else begin
            gtxtSelectStatement := 'SELECT * FROM To_BTItem WHERE ItemNo = ''' + Format(CopyStr(precResource."No.", 1, 15)) + '''';
            // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

            // if (gautRecordset.BOF and gautRecordset.EOF) then begin
            //     gautRecordset.AddNew;
            //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(precResource."No.", 1, 15));
            // end; TODO Automation

            // gautRecordset.Fields.Item('AccountingItemNo').Value := Format(CopyStr(precResource."No.", 1, 15)); TODO Automation
            // gautRecordset.Fields.Item('HandHeldDesc').Value := Format(CopyStr(precResource.Name, 1, 20));
            // gautRecordset.Fields.Item('Description').Value := precResource.Name;
            // gautRecordset.Fields.Item('PerCode').Value := Format('1');
            // gautRecordset.Fields.Item('DecimalPlaces').Value := Format('2');
            // gautRecordset.Fields.Item('UnitPrice').Value := Format(precResource."Unit Price");
            // gautRecordset.Fields.Item('ChangePrice').Value := 'T';
            // gautRecordset.Fields.Item('Taxable1').Value := 'T';
            // gautRecordset.Fields.Item('Taxable2').Value := 'T';
            // gautRecordset.Fields.Item('Taxable3').Value := 'T';
            // gautRecordset.Fields.Item('PartialQty').Value := 'T';
            // gautRecordset.Fields.Item('AllowFree').Value := 'T';
            // gautRecordset.Fields.Item('RemitFlag').Value := 'O';
            // gautRecordset.Fields.Item('LongItemDescription').Value := precResource.Name + ' ' + CopyStr(precResource."Name 2", 1, 19);
            // gautRecordset.Fields.Item('Service').Value := 'T';
            // gautRecordset.Fields.Item('RemitTo').Value := Format(grecIntegrationSetup."Remit-To Code"); TODO Automation

            // if precResource.Blocked then begin
            //     gautRecordset.Fields.Item('Retired').Value := 'T';
            //     gautRecordset.Fields.Item('RetiredDate').Value := Today;
            // end; TODO Automation

            //if lrecCatCodeMapping.Get(lrecCatCodeMapping.Type::Resource, precResource."Resource Group No.") then
            //     gautRecordset.Fields.Item('ProductGroupNo').Value := lrecCatCodeMapping."Route Admin. Category Code"; TODO Automation

            // if precResource."Base Unit of Measure" <> '' then begin
            //     gautRecordset.Fields.Item('AccountingUOM').Value := precResource."Base Unit of Measure";
            //     if lrecUOMMapping.Get(precResource."Base Unit of Measure") then begin
            //         gautRecordset.Fields.Item('UnitUOM').Value := lrecUOMMapping."Route Administrator UOM Code";
            //     end else begin
            //         gautRecordset.Fields.Item('UnitUOM').Value := '';
            //         gautRecordset.Fields.Item('AccountingUOM').Value := '';
            //     end; TODO Automation
            // end else begin
            //     gautRecordset.Fields.Item('UnitUOM').Value := '';
            //     gautRecordset.Fields.Item('AccountingUOM').Value := ''; TODO Automation
            //end;

            //Comments
            lrecCommentLine.SetRange("Table Name", lrecCommentLine."Table Name"::Resource);
            lrecCommentLine.SetRange("No.", precResource."No.");
            if lrecCommentLine.Find('+') then begin
                repeat
                    ltxtCurrComment := lrecCommentLine.Comment;
                    ltxtComment := ltxtCurrComment + ' ' + ltxtComment;
                until (lrecCommentLine.Next(-1) = 0) or (StrLen(ltxtComment) >= 512);

                if StrLen(ltxtComment) > 512 then
                    ltxtComment2 := CopyStr(ltxtComment, (StrLen(ltxtComment) - 512), 512)
                else
                    ltxtComment2 := ltxtComment;
                // gautRecordset.Fields.Item('Comments').Value := Format(ltxtComment2); TODO Automation
            end;

            // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
            // gautRecordset.Update; TODO Automation

            // gautRecordset.Close; TODO Automation
        end;

        precResource."QIX Processed" := true;
        precResource.Modify;
    end;

    procedure UpdatePricing()
    var
        lrecBeltekPriceMapping: Record "QIX Beltek Price Sched. Map.";
    begin
        if lrecBeltekPriceMapping.Find('-') then begin
            //
            gintTotalCount := lrecBeltekPriceMapping.Count;
            gintCount := 0;
            //
            repeat
                //
                gintCount += 1;
                gdlgWindow.Update(2, 'Pricing...');
                gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);
                //
                gtxtSelectStatement := 'SELECT * FROM To_BTPricing WHERE PriceSchedule = ''' +
                                        lrecBeltekPriceMapping."Route Admin. Price Schedule" + '''';
            // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

            // if (gautRecordset.BOF and gautRecordset.EOF) then begin
            //     gautRecordset.AddNew;
            //     gautRecordset.Fields.Item('PriceSchedule').Value := lrecBeltekPriceMapping."Route Admin. Price Schedule";
            // end; TODO Automation

            // if lrecBeltekPriceMapping.Description <> '' then
            //     gautRecordset.Fields.Item('Description').Value := CopyStr(lrecBeltekPriceMapping.Description, 1, 20)
            // else
            //     gautRecordset.Fields.Item('Description').Value := 'Price Group'; TODO Automation

            // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation

            // gautRecordset.Update; TODO Automation
            // gautRecordset.Close; TODO Automation
            until lrecBeltekPriceMapping.Next = 0;
        end;
    end;

    procedure UpdatePricingDetail()
    var
        lrecSalesPrices: Record "Sales Price";
        lrecBeltekPriceMapping: Record "QIX Beltek Price Sched. Map.";
        lrecResourcePrices: Record "Resource Price";
        lrecResource: Record Resource;
    begin
        lrecBeltekPriceMapping.SetRange(Type, lrecBeltekPriceMapping.Type::Item);
        if lrecBeltekPriceMapping.Find('-') then begin
            repeat
                lrecSalesPrices.SetCurrentKey("Sales Type", "Sales Code", "Item No.", "Starting Date", "Currency Code", "Variant Code",
                                              "Unit of Measure Code", "Minimum Quantity");
                lrecSalesPrices.SetRange("Sales Type", lrecSalesPrices."Sales Type"::"Customer Price Group");
                lrecSalesPrices.SetRange("Sales Code", lrecBeltekPriceMapping."Price Group");
                if lrecSalesPrices.Find('-') then begin
                    //
                    gintTotalCount := lrecSalesPrices.Count;
                    gintCount := 0;
                    //
                    repeat
                        //
                        gintCount += 1;
                        gdlgWindow.Update(2, 'Pricing Detail...');
                        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);
                        //

                        gtxtSelectStatement := 'SELECT * FROM To_BTPricingDetail WHERE PriceSchedule = ''' +
                                                lrecBeltekPriceMapping."Route Admin. Price Schedule" + '''' + 'AND ItemNo = ''' +
                                                lrecSalesPrices."Item No." + '''';
                    // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

                    // if (gautRecordset.BOF and gautRecordset.EOF) then begin
                    //     gautRecordset.AddNew;
                    //     gautRecordset.Fields.Item('PriceSchedule').Value := lrecBeltekPriceMapping."Route Admin. Price Schedule";
                    //     gautRecordset.Fields.Item('ItemNo').Value := lrecSalesPrices."Item No.";
                    // end; TODO Automation

                    // gautRecordset.Fields.Item('UnitSell').Value := lrecSalesPrices."Unit Price"; TODO Automation
                    // gautRecordset.Fields.Item('UnitReturn').Value := lrecSalesPrices."Unit Price"; TODO Automation
                    // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
                    // gautRecordset.Update; TODO Automation
                    // gautRecordset.Close TODO Automation
                    until lrecSalesPrices.Next = 0;
                end;
            until lrecBeltekPriceMapping.Next = 0;
        end;
        //Resources
        //Actually need to loop through resources
        if lrecResource.Find('-') then begin
            repeat
                lrecBeltekPriceMapping.SetRange(Type, lrecBeltekPriceMapping.Type::Resource);
                lrecBeltekPriceMapping.SetRange("Price Group", lrecResource."Resource Group No.");
                if lrecBeltekPriceMapping.Find('-') then begin
                    repeat
                        //>> QIX01.01.01_RPA Start
                        //lrecResourcePrices.SETCURRENTKEY("Job No.",Type,Code,"Work Type Code","Currency Code");
                        //lrecResourcePrices.SETRANGE("Job No.");
                        //<< QIX01.01.01_RPA End
                        lrecResourcePrices.SetRange(Type, lrecResourcePrices.Type::"Group(Resource)");
                        lrecResourcePrices.SetRange(Code, lrecBeltekPriceMapping."Price Group");
                        lrecResourcePrices.SetRange("Work Type Code");
                        lrecResourcePrices.SetRange("Currency Code");
                        if lrecResourcePrices.Find('-') then begin
                            //
                            gintTotalCount += lrecResourcePrices.Count;
                            gintCount += 0;
                            //
                            repeat
                                //
                                gintCount += 1;
                                gdlgWindow.Update(2, 'Pricing Detail...');
                                gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);
                                //

                                gtxtSelectStatement := 'SELECT * FROM To_BTPricingDetail WHERE PriceSchedule = ''' +
                                                        lrecBeltekPriceMapping."Route Admin. Price Schedule" + '''' + 'AND ItemNo = ''' +
                                                        lrecResource."No." + '''';
                            // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

                            // if (gautRecordset.BOF and gautRecordset.EOF) then begin
                            //     gautRecordset.AddNew;
                            //     gautRecordset.Fields.Item('PriceSchedule').Value := lrecBeltekPriceMapping."Route Admin. Price Schedule";
                            //     gautRecordset.Fields.Item('ItemNo').Value := lrecResource."No.";
                            // end; TODO Automation

                            // gautRecordset.Fields.Item('UnitSell').Value := lrecResourcePrices."Unit Price"; TODO Automation
                            // gautRecordset.Fields.Item('UnitReturn').Value := lrecResourcePrices."Unit Price"; TODO Automation
                            // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
                            // gautRecordset.Update; TODO Automation
                            // gautRecordset.Close
                            until lrecResourcePrices.Next = 0;
                        end;
                    until lrecBeltekPriceMapping.Next = 0;
                end else begin
                    //Put record in using Unit Price
                    //
                    gintTotalCount += lrecResourcePrices.Count;
                    gintCount += 0;
                    //
                    //
                    gintCount += 1;
                    gdlgWindow.Update(2, 'Pricing Detail...');
                    gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);
                    //

                    gtxtSelectStatement := 'SELECT * FROM To_BTPricingDetail WHERE PriceSchedule = ''' +
                                             lrecBeltekPriceMapping."Route Admin. Price Schedule" + '''' + 'AND ItemNo = ''' +
                                             lrecResource."No." + '''';
                    // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

                    // if (gautRecordset.BOF and gautRecordset.EOF) then begin
                    //     gautRecordset.AddNew;
                    //     gautRecordset.Fields.Item('PriceSchedule').Value := lrecBeltekPriceMapping."Route Admin. Price Schedule";
                    //     gautRecordset.Fields.Item('ItemNo').Value := lrecResource."No.";
                    // end; TODO Automation

                    // gautRecordset.Fields.Item('UnitSell').Value := lrecResource."Unit Price"; TODO Automation
                    // gautRecordset.Fields.Item('UnitReturn').Value := lrecResource."Unit Price"; TODO Automation
                    // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
                    // gautRecordset.Update; TODO Automation
                    // gautRecordset.Close
                end;
            until lrecResource.Next = 0;
        end;
    end;

    procedure UpdateARInvoices(precSalesInvHeader: Record "Sales Invoice Header"; pdecRemainingAmt: Decimal)
    var
        lrecCustomer: Record Customer;
    begin
        //Need to find customer based on search Name
        /*
        gintCount += 1;
        gdlgWindow.UPDATE(2,'AR Invoices...');
        gdlgWindow.UPDATE(3,ROUND(gintCount/gintTotalCount)*10000);
        */

        if lrecCustomer.Get(precSalesInvHeader."Bill-to Customer No.") then begin
            gtxtSelectStatement := 'SELECT * FROM To_BTARInvoice WHERE CustomerNo = ''' +
                                   Format(CopyStr(DelChr(lrecCustomer."Search Name", '=', ''''), 1, 8)) + '''' + 'AND Date = ''' +
                                    Format(precSalesInvHeader."Document Date", 0, '<Year4>-<Month,2>-<Day,2>') + ' 00:00:00.000' + '''' +
                                    ' AND InvoiceNo = ''' +
                                    precSalesInvHeader."No." + '''';

            // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

            // if (gautRecordset.BOF and gautRecordset.EOF) then begin
            //     gautRecordset.AddNew;
            //     gautRecordset.Fields.Item('CustomerNo').Value := Format(CopyStr(lrecCustomer."Search Name", 1, 8));
            //     gautRecordset.Fields.Item('Date').Value := precSalesInvHeader."Document Date";
            //     gautRecordset.Fields.Item('InvoiceNo').Value := precSalesInvHeader."No.";
            // end; TODO Automation

            // gautRecordset.Fields.Item('Amount').Value := pdecRemainingAmt; TODO Automation
            // gautRecordset.Fields.Item('OriginalAmount').Value := pdecRemainingAmt; TODO Automation
            // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
            // gautRecordset.Update; TODO Automation
            // gautRecordset.Close
        end;

    end;

    procedure UpdateInvoices(precSalesHeader: Record "Sales Header")
    var
        lrecSalesLine: Record "Sales Line";
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
        lrecTermsMapping: Record "QIX BelTek Payment Terms Map.";
        lrecSalespersonMapping: Record "QIX BelTek Salesperson Mapping";
        lrecCustomer: Record Customer;
        lrecCustomer2: Record Customer;
        // lautRecordset: Automation;
        ltxtSelectStatement: Text[200];
        lintCounter: Integer;
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Invoices...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        gtxtSelectStatement := 'SELECT * FROM To_BTHeader WHERE InvoiceNo = ''' +
                                Format(CopyStr(precSalesHeader."No.", 1, 11)) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3);

        precSalesHeader.CalcFields("Amount Including VAT");

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('InvoiceNo').Value := Format(CopyStr(precSalesHeader."No.", 1, 11));
        // end; TODO Automation


        //gautRecordset.Fields.Item('TransDateTime').Value       := ;//New field to be created
        // gautRecordset.Fields.Item('OrderNo').Value := Format(CopyStr(precSalesHeader."No.", 1, 11)); TODO Automation
        ;
        //gautRecordset.Fields.Item('PONumber').Value            := precSalesHeader."PO No."; //New field to be created
        if precSalesHeader."Location Code" <> '' then begin
            //if lrecLocationMapping.Get(precSalesHeader."Location Code") then
            //     gautRecordset.Fields.Item('WarehouseNo').Value := lrecLocationMapping."Route Administrator Loc. Code"; TODO Automation
            // gautRecordset.Fields.Item('WarehouseName').Value := lrecLocationMapping.Name; TODO Automation
        end;
        if precSalesHeader."Salesperson Code" <> '' then begin
            if lrecSalespersonMapping.Get(precSalesHeader."Salesperson Code") then begin
                //gautRecordset.Fields.Item('RouteNo').Value           := lrecSalespersonMapping."Beltek Salesperson Code";
                // gautRecordset.Fields.Item('RouteNo').Value := lrecSalespersonMapping."Salesperson Code"; TODO Automation
                // gautRecordset.Fields.Item('RouteName').Value := lrecSalespersonMapping.Name; 
                // gautRecordset.Fields.Item('SalesRepNo').Value := lrecSalespersonMapping."Route Admin. Salesperson Code";
                // gautRecordset.Fields.Item('SalesRepName').Value := lrecSalespersonMapping.Name;
                // gautRecordset.Fields.Item('RouteSalesRepNo').Value := lrecSalespersonMapping."Route Admin. Salesperson Code";
                // gautRecordset.Fields.Item('RouteSalesRepName').Value := lrecSalespersonMapping.Name; 
            end;
        end;
        //gautRecordset.Fields.Item('CustNo').Value                := FORMAT(COPYSTR(precSalesHeader."Sell-to Customer No.",1,8));
        // if lrecCustomer.Get(precSalesHeader."Sell-to Customer No.") then
        //     gautRecordset.Fields.Item('CustNo').Value := Format(CopyStr(lrecCustomer."Search Name", 1, 8)); TODO Automation
        // gautRecordset.Fields.Item('CustName').Value := precSalesHeader."Sell-to Customer Name";
        // gautRecordset.Fields.Item('CustAddress1').Value := precSalesHeader."Sell-to Address";
        // gautRecordset.Fields.Item('CustAddress2').Value := precSalesHeader."Sell-to Address 2";
        // gautRecordset.Fields.Item('CustCity').Value := precSalesHeader."Sell-to City";
        // gautRecordset.Fields.Item('CustState').Value := precSalesHeader."Sell-to County";
        // gautRecordset.Fields.Item('CustCountry').Value := precSalesHeader."Sell-to Country/Region Code";
        // gautRecordset.Fields.Item('CustZipCode').Value := precSalesHeader."Sell-to Post Code";
        // if lrecCustomer.Get(precSalesHeader."Sell-to Customer No.") then begin
        //     gautRecordset.Fields.Item('CustPhone').Value := lrecCustomer."Phone No.";
        // end; TODO Automation
        // if precSalesHeader."Payment Terms Code" <> '' then begin
        //     if lrecTermsMapping.Get(precSalesHeader."Payment Terms Code") then
        //         gautRecordset.Fields.Item('Terms').Value := lrecTermsMapping."Route Administrator Terms Code";
        // end; TODO Automation

        //gautRecordset.Fields.Item('BillTo').Value                := FORMAT(COPYSTR(precSalesHeader."Bill-to Customer No.",1,8));
        // if lrecCustomer2.Get(precSalesHeader."Bill-to Customer No.") then
        //     gautRecordset.Fields.Item('BillTo').Value := Format(CopyStr(lrecCustomer2."Search Name", 1, 8));
        // gautRecordset.Fields.Item('BillName').Value := precSalesHeader."Bill-to Name";
        // gautRecordset.Fields.Item('BillAddress1').Value := precSalesHeader."Bill-to Address";
        // gautRecordset.Fields.Item('BillAddress2').Value := precSalesHeader."Bill-to Address 2";
        // gautRecordset.Fields.Item('BillCity').Value := precSalesHeader."Bill-to City";
        // gautRecordset.Fields.Item('BillState').Value := precSalesHeader."Bill-to County";
        // gautRecordset.Fields.Item('BillCountry').Value := precSalesHeader."Bill-to Country/Region Code";
        // gautRecordset.Fields.Item('BillZipCode').Value := precSalesHeader."Bill-to Post Code";
        // if lrecCustomer.Get(precSalesHeader."Bill-to Customer No.") then begin
        //     gautRecordset.Fields.Item('BillPhone').Value := lrecCustomer."Phone No.";
        // end; TODO Automation

        // gautRecordset.Fields.Item('PrintRemit').Value := 'T'; TODO Automation
        // gautRecordset.Fields.Item('RemitTo').Value := '1';
        // gautRecordset.Fields.Item('InvoiceTotal').Value := precSalesHeader."Amount Including VAT";
        // gautRecordset.Fields.Item('CheckAmount').Value := precSalesHeader."Amount Including VAT";
        // gautRecordset.Fields.Item('DisplayLongItemDesc').Value := 'T';
        // gautRecordset.Fields.Item('DisplayPricing').Value := 'T';
        // gautRecordset.Fields.Item('DisplayQtyOrdered').Value := 'T';
        // gautRecordset.Fields.Item('PrintPayment').Value := 'F';
        // gautRecordset.Fields.Item('Voided').Value := 'F';
        // gautRecordset.Fields.Item('AccountingFlag').Value := 'T';
        // gautRecordset.Fields.Item('Posted').Value := 'T';
        // gautRecordset.Fields.Item('InvoiceTitle').Value := Format(precSalesHeader."Document Type");
        // gautRecordset.Fields.Item('AccountingFlag2').Value := 'T'; TODO Automation

        //Fields to Get from BTTax
        // Create(lautRecordset, true, true); TODO Automation
        // ltxtSelectStatement := 'SELECT * FROM BTTax'; TODO Automation
        // lautRecordset.Open(ltxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if not (lautRecordset.BOF and lautRecordset.EOF) then begin
        //     gautRecordset.Fields.Item('Tax1Desc').Value := lautRecordset.Fields.Item('Tax1Desc').Value;
        //     gautRecordset.Fields.Item('Tax2Desc').Value := lautRecordset.Fields.Item('Tax2Desc').Value;
        //     gautRecordset.Fields.Item('Tax3Desc').Value := lautRecordset.Fields.Item('Tax3Desc').Value;
        //     gautRecordset.Fields.Item('Tax1Short').Value := lautRecordset.Fields.Item('Tax1Short').Value;
        //     gautRecordset.Fields.Item('Tax2Short').Value := lautRecordset.Fields.Item('Tax2Short').Value;
        //     gautRecordset.Fields.Item('Tax3Short').Value := lautRecordset.Fields.Item('Tax3Short').Value;
        // end; TODO Automation
        // lautRecordset.Close;
        //Fields to Get from BTRemit
        ltxtSelectStatement := 'SELECT * FROM BTRemit WHERE RemitTo =''' + '1' + '''';
        // lautRecordset.Open(ltxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if not (lautRecordset.BOF and lautRecordset.EOF) then begin
        //     gautRecordset.Fields.Item('RemitName').Value := lautRecordset.Fields.Item('Name').Value;
        //     gautRecordset.Fields.Item('RemitAddress1').Value := lautRecordset.Fields.Item('Address1').Value;
        //     gautRecordset.Fields.Item('RemitAddress2').Value := lautRecordset.Fields.Item('Address2').Value;
        //     gautRecordset.Fields.Item('RemitCity').Value := lautRecordset.Fields.Item('City').Value;
        //     gautRecordset.Fields.Item('RemitState').Value := lautRecordset.Fields.Item('State').Value;
        //     gautRecordset.Fields.Item('RemitCountry').Value := lautRecordset.Fields.Item('Country').Value;
        //     gautRecordset.Fields.Item('RemitZipCode').Value := lautRecordset.Fields.Item('ZipCode').Value;
        //     gautRecordset.Fields.Item('RemitPhone').Value := lautRecordset.Fields.Item('Phone').Value;
        //     gautRecordset.Fields.Item('Tax1RegistrationNo').Value := lautRecordset.Fields.Item('Tax1RegistrationNo').Value;
        //     gautRecordset.Fields.Item('Tax2RegistrationNo').Value := lautRecordset.Fields.Item('Tax2RegistrationNo').Value;
        //     gautRecordset.Fields.Item('Tax3RegistrationNo').Value := lautRecordset.Fields.Item('Tax3RegistrationNo').Value; TODO Automation

        //end;
        // lautRecordset.Close; TODO Automation

        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation
        // gautRecordset.Close; TODO Automation

        lrecSalesLine.SetRange("Document Type", precSalesHeader."Document Type");
        lrecSalesLine.SetRange("Document No.", precSalesHeader."No.");
        lrecSalesLine.SetFilter(Type, '%1|%2', lrecSalesLine.Type::Item, lrecSalesLine.Type::Resource);
        if lrecSalesLine.Find('-') then begin
            lintCounter := 0;
            repeat
                lintCounter += 1;
                UpdateInvoiceLines(lrecSalesLine, lintCounter);
            until lrecSalesLine.Next = 0;
        end;

        precSalesHeader."QIX Processed" := true;
        precSalesHeader.Modify;
    end;

    procedure UpdateInvoiceLines(precSalesLine: Record "Sales Line"; pintLineNo: Integer)
    var
        lrecUOMMapping: Record "QIX BelTek UOM Mapping";
        lrecCustomer: Record Customer;
    begin
        gtxtSelectStatement := 'SELECT * FROM To_BTDetail WHERE InvoiceNo = ''' +
                                Format(CopyStr(precSalesLine."Document No.", 1, 11)) + '''' + 'AND OrderLine = ''' +
                                Format(pintLineNo) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('InvoiceNo').Value := Format(CopyStr(precSalesLine."Document No.", 1, 11));
        //     gautRecordset.Fields.Item('OrderLine').Value := Format(pintLineNo);
        // end; TODO Automation
        //gautRecordset.Fields.Item('TransDateTime').Value       := ; //New Field
        // gautRecordset.Fields.Item('TransType').Value := 'S'; TODO Automation
        //gautRecordset.Fields.Item('TransCode').Value           := ; //Only needed if TransTyp = 'C' or 'F'
        //gautRecordset.Fields.Item('TransDesc').Value           := ; //Only needed if TransTyp = 'C' or 'F'
        // gautRecordset.Fields.Item('TransReturnType').Value := '0'; TODO Automation
        if lrecCustomer.Get(precSalesLine."Sell-to Customer No.") then
            //     gautRecordset.Fields.Item('CustNo').Value := Format(CopyStr(lrecCustomer."Search Name", 1, 8)); TODO Automation
            // gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(precSalesLine."No.", 1, 15)); TODO Automation
            ;
        // gautRecordset.Fields.Item('PerCode').Value := '1'; TODO Automation
        if precSalesLine."Unit of Measure" <> '' then begin
            if lrecUOMMapping.Get(precSalesLine."Unit of Measure") then begin
                // gautRecordset.Fields.Item('UnitOfMeasure').Value := lrecUOMMapping."Route Administrator UOM Code"; TODO Automation
            end else begin
                // gautRecordset.Fields.Item('UnitOfMeasure').Value := ' '; TODO Automation
            end;
        end;
        // gautRecordset.Fields.Item('DecimalPlaces').Value := '2';
        // gautRecordset.Fields.Item('UnitFlag').Value := '2';
        // if precSalesLine."Tax Liable" then begin
        //     gautRecordset.Fields.Item('Taxable1').Value := 'T';
        //     gautRecordset.Fields.Item('Taxable2').Value := 'T';
        //     gautRecordset.Fields.Item('Taxable3').Value := 'T';
        // end; TODO Automation
        // gautRecordset.Fields.Item('Qty').Value := precSalesLine.Quantity;
        // gautRecordset.Fields.Item('QtyOrder').Value := precSalesLine.Quantity;
        // gautRecordset.Fields.Item('ListPrice').Value := precSalesLine."Unit Price";
        // gautRecordset.Fields.Item('RegularExtension').Value := precSalesLine."Line Amount";
        // gautRecordset.Fields.Item('Extension').Value := precSalesLine."Line Amount";
        // gautRecordset.Fields.Item('Posted').Value := 'T';
        // gautRecordset.Fields.Item('LongItemDescription').Value := precSalesLine.Description + CopyStr(precSalesLine."Description 2", 1, 20);
        // ;
        // gautRecordset.Fields.Item('PartialQty').Value := 'T';
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U';


        // gautRecordset.Update; TODO Automation
        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateOrders(precSalesHeader: Record "Sales Header")
    var
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
        lrecSalespersonMapping: Record "QIX BelTek Salesperson Mapping";
        // lautRecordset: Automation; TODO Automation
        ltxtSelectStatement: Text[200];
        lrecSalesLine: Record "Sales Line";
        lintCounter: Integer;
        lrecCustomer: Record Customer;
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Orders...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        gtxtSelectStatement := 'SELECT * FROM To_BTTransactionHeader WHERE TransactionNo = ''' +
                                Format(CopyStr(precSalesHeader."No.", 1, 11)) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        precSalesHeader.CalcFields("Amount Including VAT");

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('TransactionNo').Value := Format(CopyStr(precSalesHeader."No.", 1, 11));
        // end; TODO Automation

        // gautRecordset.Fields.Item('TransactionType').Value := 'O'; TODO Automation
        //gautRecordset.Fields.Item('TransDate').Value := precSalesHeader."Order Date";
        // gautRecordset.Fields.Item('OrderNo').Value := Format(CopyStr(precSalesHeader."No.", 1, 11)); TODO Automation
        if Format(precSalesHeader."Order Date") <> '' then
            // gautRecordset.Fields.Item('OrderDate').Value := precSalesHeader."Order Date"; TODO Automation
            //gautRecordset.Fields.Item('PONumber').Value            := precSalesHeader."PO No."; //New field to be created
            if precSalesHeader."Location Code" <> '' then begin
                //if lrecLocationMapping.Get(precSalesHeader."Location Code") then
                //     gautRecordset.Fields.Item('WarehouseNo').Value := lrecLocationMapping."Route Administrator Loc. Code"; TODO Automation
                // gautRecordset.Fields.Item('WarehouseName').Value := lrecLocationMapping.Name; TODO Automation
            end;
        if precSalesHeader."Salesperson Code" <> '' then begin
            if lrecSalespersonMapping.Get(precSalesHeader."Salesperson Code") then begin
                //gautRecordset.Fields.Item('RouteNo').Value           := lrecSalespersonMapping."Beltek Salesperson Code";
                // gautRecordset.Fields.Item('RouteNo').Value := lrecSalespersonMapping."Salesperson Code";
                // gautRecordset.Fields.Item('RouteName').Value := lrecSalespersonMapping.Name;
                // gautRecordset.Fields.Item('SalesRepNo').Value := lrecSalespersonMapping."Route Admin. Salesperson Code";
                // gautRecordset.Fields.Item('SalesRepName').Value := lrecSalespersonMapping.Name;
                // gautRecordset.Fields.Item('RouteSalesRepNo').Value := lrecSalespersonMapping."Route Admin. Salesperson Code";
                // gautRecordset.Fields.Item('RouteSalesRepName').Value := lrecSalespersonMapping.Name; TODO Automation
            end;
        end;

        if lrecCustomer.Get(precSalesHeader."Sell-to Customer No.") then
            // gautRecordset.Fields.Item('CustNo').Value := Format(CopyStr(lrecCustomer."Search Name", 1, 8)); TODO Automation


            // gautRecordset.Fields.Item('PrintRemit').Value := 'T'; TODO Automation
            // gautRecordset.Fields.Item('RemitTo').Value := '1'; TODO Automation

            // if lrecCustomer.Get(precSalesHeader."Bill-to Customer No.") then
            //     gautRecordset.Fields.Item('BillTo').Value := Format(CopyStr(lrecCustomer."Search Name", 1, 8)); TODO Automation
            // gautRecordset.Fields.Item('InvoiceTotal').Value := precSalesHeader."Amount Including VAT";
            // gautRecordset.Fields.Item('DisplayPricing').Value := 'T';
            // gautRecordset.Fields.Item('DisplayQtyOrdered').Value := 'T';
            // gautRecordset.Fields.Item('RecalculatePreorder').Value := 'T';
            // gautRecordset.Fields.Item('DisplayLongItemDesc').Value := 'T';
            // gautRecordset.Fields.Item('HideItemHHCDesc').Value := 'T';
            // gautRecordset.Fields.Item('ConvertStandingOrderTo').Value := 'O';
            // gautRecordset.Fields.Item('Forecasted').Value := 'F'; TODO Automation

            //Fields to Get from BTTax
            // Create(lautRecordset, true, true); TODO Automation
            ltxtSelectStatement := 'SELECT * FROM BTTax';
        // lautRecordset.Open(ltxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if not (lautRecordset.BOF and lautRecordset.EOF) then begin
        //     gautRecordset.Fields.Item('Tax1Desc').Value := lautRecordset.Fields.Item('Tax1Desc').Value;
        //     gautRecordset.Fields.Item('Tax2Desc').Value := lautRecordset.Fields.Item('Tax2Desc').Value;
        //     gautRecordset.Fields.Item('Tax3Desc').Value := lautRecordset.Fields.Item('Tax3Desc').Value;
        //     gautRecordset.Fields.Item('Tax1Short').Value := lautRecordset.Fields.Item('Tax1Short').Value;
        //     gautRecordset.Fields.Item('Tax2Short').Value := lautRecordset.Fields.Item('Tax2Short').Value;
        //     gautRecordset.Fields.Item('Tax3Short').Value := lautRecordset.Fields.Item('Tax3Short').Value;
        // end; TODO Automation
        // lautRecordset.Close; TODO Automation

        //Fields to Get from BTRemit
        ltxtSelectStatement := 'SELECT * FROM BTRemit WHERE RemitTo =''' + '1' + '''';
        // lautRecordset.Open(ltxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if not (lautRecordset.BOF and lautRecordset.EOF) then begin
        //     gautRecordset.Fields.Item('RemitName').Value := lautRecordset.Fields.Item('Name').Value;
        //     gautRecordset.Fields.Item('RemitAddress1').Value := lautRecordset.Fields.Item('Address1').Value;
        //     gautRecordset.Fields.Item('RemitAddress2').Value := lautRecordset.Fields.Item('Address2').Value;
        //     gautRecordset.Fields.Item('RemitCity').Value := lautRecordset.Fields.Item('City').Value;
        //     gautRecordset.Fields.Item('RemitState').Value := lautRecordset.Fields.Item('State').Value;
        //     gautRecordset.Fields.Item('RemitCountry').Value := lautRecordset.Fields.Item('Country').Value;
        //     gautRecordset.Fields.Item('RemitZipCode').Value := lautRecordset.Fields.Item('ZipCode').Value;
        //     gautRecordset.Fields.Item('RemitPhone').Value := lautRecordset.Fields.Item('Phone').Value;
        //     gautRecordset.Fields.Item('Tax1RegistrationNo').Value := lautRecordset.Fields.Item('Tax1RegistrationNo').Value;
        //     gautRecordset.Fields.Item('Tax2RegistrationNo').Value := lautRecordset.Fields.Item('Tax2RegistrationNo').Value;
        //     gautRecordset.Fields.Item('Tax3RegistrationNo').Value := lautRecordset.Fields.Item('Tax3RegistrationNo').Value;

        // end; TODO Automation
        // lautRecordset.Close; TODO Automation

        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation
        // gautRecordset.Close; TODO Automation

        lrecSalesLine.SetRange("Document Type", precSalesHeader."Document Type");
        lrecSalesLine.SetRange("Document No.", precSalesHeader."No.");
        lrecSalesLine.SetFilter(Type, '%1|%2', lrecSalesLine.Type::Item, lrecSalesLine.Type::Resource);
        lrecSalesLine.SetFilter("No.", '<>%1', '');
        if lrecSalesLine.Find('-') then begin
            lintCounter := 0;
            repeat
                lintCounter += 1;
                UpdateOrderLines(lrecSalesLine, lintCounter, precSalesHeader."Order Date");
            until lrecSalesLine.Next = 0;
        end;

        precSalesHeader."QIX Processed" := true;
        precSalesHeader.Modify;
    end;

    procedure UpdateOrderLines(precSalesLine: Record "Sales Line"; pintLineNo: Integer; pdteOrderDate: Date)
    var
        lrecCustomer: Record Customer;
    begin
        gtxtSelectStatement := 'SELECT * FROM To_BTTransactionDetail WHERE TransactionNo = ''' +
                                Format(CopyStr(precSalesLine."Document No.", 1, 11)) + '''' + 'AND OrderLine = ''' +
                                Format(pintLineNo) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('TransactionNo').Value := Format(CopyStr(precSalesLine."Document No.", 1, 11));
        //     gautRecordset.Fields.Item('OrderLine').Value := Format(pintLineNo);
        //     gautRecordset.Fields.Item('UnitFlag').Value := 'T';
        // end; TODO Automation

        // gautRecordset.Fields.Item('TransactionType').Value := 'O'; TODO Automation

        if Format(pdteOrderDate) <> '' then
            //     gautRecordset.Fields.Item('TransDate').Value := pdteOrderDate; TODO Automation
            // gautRecordset.Fields.Item('TransType').Value := 'S'; TODO Automation
            //gautRecordset.Fields.Item('TransCode').Value     := ; //Only needed if TransTyp = 'C' or 'F'
            //gautRecordset.Fields.Item('TransDesc').Value     := ; //Only needed if TransTyp = 'C' or 'F'
            // gautRecordset.Fields.Item('TransReturnType').Value := '0'; TODO Automation
            if lrecCustomer.Get(precSalesLine."Sell-to Customer No.") then
                //     gautRecordset.Fields.Item('CustNo').Value := Format(CopyStr(lrecCustomer."Search Name", 1, 8)); TODO Automation
                // gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(precSalesLine."No.", 1, 15)); TODO Automation
                ;
        // gautRecordset.Fields.Item('Qty').Value := precSalesLine.Quantity; TODO Automation
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation

        // gautRecordset.Update; TODO Automation
        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdatePurchaseOrders(precPurchaseHeader: Record "Purchase Header")
    var
        lrecPurchaseLine: Record "Purchase Line";
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
        lrecSalespersonMapping: Record "QIX BelTek Salesperson Mapping";
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Purchase Orders...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        gtxtSelectStatement := 'SELECT * FROM To_BTPurchaseOrderHeader WHERE PurchaseOrderNo = ''' +
                                Format(CopyStr(precPurchaseHeader."No.", 1, 9)) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        precPurchaseHeader.CalcFields("Amount Including VAT");

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('PurchaseOrderNo').Value := Format(CopyStr(precPurchaseHeader."No.", 1, 9));
        // end; TODO Automation
        if precPurchaseHeader."Location Code" <> '' then begin
            // if lrecLocationMapping.Get(precPurchaseHeader."Location Code") then
            // gautRecordset.Fields.Item('WarehouseNo').Value := lrecLocationMapping."Route Administrator Loc. Code"; TODO Automation
        end;
        if precPurchaseHeader."Purchaser Code" <> '' then begin
            if lrecSalespersonMapping.Get(precPurchaseHeader."Purchaser Code") then begin
                //gautRecordset.Fields.Item('RouteNo').Value      := lrecSalespersonMapping."Beltek Salesperson Code";
                // gautRecordset.Fields.Item('RouteNo').Value := lrecSalespersonMapping."Salesperson Code"; TODO Automation
                // gautRecordset.Fields.Item('RouteName').Value := lrecSalespersonMapping.Name; TODO Automation
            end;
        end;

        // gautRecordset.Fields.Item('Total').Value := precPurchaseHeader."Amount Including VAT"; TODO Automation
        // gautRecordset.Fields.Item('AccountingFlag').Value := 'T'; TODO Automation
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Close; TODO Automation

        lrecPurchaseLine.SetRange("Document Type", precPurchaseHeader."Document Type");
        lrecPurchaseLine.SetRange("Document No.", precPurchaseHeader."No.");
        lrecPurchaseLine.SetFilter(Type, '%1', lrecPurchaseLine.Type::Item);
        lrecPurchaseLine.SetFilter("No.", '<>%1', '');
        if lrecPurchaseLine.Find('-') then begin
            repeat
                UpdatePurchaseOrderLines(lrecPurchaseLine);
            until lrecPurchaseLine.Next = 0;
        end;

        precPurchaseHeader."QIX Processed" := true;
        precPurchaseHeader.Modify;
    end;

    procedure UpdatePurchaseOrderLines(precPurchaseLine: Record "Purchase Line")
    begin
        gtxtSelectStatement := 'SELECT * FROM To_BTPurchaseOrderDetail WHERE PurchaseOrderNo = ''' +
                                Format(CopyStr(precPurchaseLine."Document No.", 1, 9)) + '''' + 'AND ItemNo = ''' +
                                Format(CopyStr(precPurchaseLine."No.", 1, 15)) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('PurchaseOrderNo').Value := Format(CopyStr(precPurchaseLine."Document No.", 1, 9));
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(precPurchaseLine."No.", 1, 15));
        //     ;
        // end; TODO Automation


        // gautRecordset.Fields.Item('UnitQty').Value := precPurchaseLine.Quantity; TODO Automation
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation

        // gautRecordset.Update; TODO Automation
        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateImportStatus(ltxtName: Text[30])
    begin
        //IF records were exported, mark the correct record in the BTAccountingInterfaceTragger table so that
        //the system knows to pick it up.
        //Acceptable Names
        //Items, Pricing Schedule, Customers - Import, Special Pricing - Import, Invoices - Import, AR Aging,
        //AR Invoices, Inventory Balance, Orders-Imports,Remit To Exceptions,Authorized Products, Standard Loads,
        //Route Stops, Customer Category, Sales History
        gtxtSelectStatement := 'SELECT * FROM BTAccountingInterfaceTrigger WHERE Name = ''' + ltxtName + '''';
        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation
        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('Name').Value := ltxtName
        // end; TODO Automation

        // gautRecordset.Fields.Item('Status').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure ProcessSupplierItems()
    var
        lrecItem: Record Item;
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        if lrecItem.Find('-') then begin
            gintTotalCount := lrecItem.Count;
            gintCount := 0;
            repeat
                UpdateSupplierItems1(lrecItem);
            //UpdateSupplierItems2(lrecItem);
            until lrecItem.Next = 0;
        end;
    end;

    procedure UpdateSupplierItems1(precItem: Record Item)
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Supplier Items...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        gtxtSelectStatement := 'SELECT * FROM BTSupplierItems WHERE ItemNo = '''
                              + Format(CopyStr(precItem."No.", 1, 15))
                              + '''AND SupplierNo = '''
                              + Format(1)
                              + '''';
        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('SupplierNo').Value := Format('1');
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(precItem."No.", 1, 15));
        //     gautRecordset.Fields.Item('SupplierItem').Value := Format(CopyStr(precItem."No.", 1, 15));
        // end; TODO Automation

        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateSupplierItems2(precItem: Record Item)
    begin
        gtxtSelectStatement := 'SELECT * FROM BTSupplierItems WHERE ItemNo = '''
                              + Format(CopyStr(precItem."No.", 1, 15))
                              + '''AND SupplierNo = '''
                              + Format(2)
                              + '''';
        // gautRecordset.Open(gtxtSelectStatement, gautConnection, 0, 3); TODO Automation

        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('SupplierNo').Value := Format('2');
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(precItem."No.", 1, 15));
        //     gautRecordset.Fields.Item('SupplierItem').Value := Format(CopyStr(precItem."No.", 1, 15));
        // end; TODO Automation

        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure ProcessLoadHeader()
    var
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        if grecIntegrationSetup."Main Warehouse" <> '' then
            lrecLocationMapping.SetFilter(lrecLocationMapping."Location Code", '<>%1', grecIntegrationSetup."Main Warehouse");
        lrecLocationMapping.SetRange(lrecLocationMapping."Export Load", true);
        if lrecLocationMapping.Find('-') then begin
            gintTotalCount := lrecLocationMapping.Count;
            gintCount := 0;
            repeat
                UpdateLoadHeader(lrecLocationMapping."Route Administrator Loc. Code");
            until lrecLocationMapping.Next = 0;
            UpdateImportStatus('Standard Loads');
        end;
    end;

    procedure ProcessLoadDetail()
    var
        lrecLocationMapping: Record "QIX BelTek Location Mapping";
        lrecItem: Record Item;
        lintLineNo: Integer;
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        grecTempSalesLine.DeleteAll;

        if grecIntegrationSetup."Main Warehouse" <> '' then
            lrecLocationMapping.SetFilter(lrecLocationMapping."Location Code", '<>%1', grecIntegrationSetup."Main Warehouse");

        lrecLocationMapping.SetRange(lrecLocationMapping."Export Load", true);

        if lrecLocationMapping.Find('-') then begin
            repeat
                if lrecItem.Find('-') then begin
                    repeat
                        lrecItem.SetFilter("Location Filter", lrecLocationMapping."Location Code");
                        lrecItem.CalcFields(Inventory);
                        if lrecItem.Inventory > 0 then begin
                            //UpdateLoadDetail(lrecItem."No.",lrecLocationMapping."Beltek Location Code",lrecItem.Inventory);
                            //Insert into Temp Table
                            lintLineNo += 1;
                            grecTempSalesLine."Line No." := lintLineNo;
                            grecTempSalesLine.Type := grecTempSalesLine.Type::Item;
                            grecTempSalesLine."No." := lrecItem."No.";
                            grecTempSalesLine."Location Code" := lrecLocationMapping."Route Administrator Loc. Code";
                            grecTempSalesLine.Quantity := lrecItem.Inventory;
                            grecTempSalesLine.Insert;
                        end;
                    until lrecItem.Next = 0;
                end;
                lrecLocationMapping."Export Load" := false;
                lrecLocationMapping."Load Exported" := true;
                lrecLocationMapping.Modify;
            until lrecLocationMapping.Next = 0;
            //Now loop through Temp Table to insert
            //MESSAGE('%1',grecTempSalesLine.COUNT);
            if not grecTempSalesLine.IsEmpty then begin
                grecTempSalesLine.Find('-');
                repeat
                    //IF NOT CONFIRM('%1 : %2',TRUE,grecTempSalesLine."No.",grecTempSalesLine.Quantity) THEN ERROR('');
                    UpdateLoadDetail(grecTempSalesLine."No.", grecTempSalesLine."Location Code", grecTempSalesLine.Quantity);
                until grecTempSalesLine.Next = 0;
            end;
        end;
    end;

    procedure DeleteOldLoadHeader()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
    begin
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gtxtSelectStatement := 'SELECT * FROM To_BTStandardLoadHeader';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation

        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst;
        //     repeat
        //         gautRecordset.Delete;
        //         gautRecordset.Update;
        //         gautRecordset.MoveNext
        //     until gautRecordset.EOF;
        // end; TODO Automation


        // gautRecordset.Close; TODO Automation
    end;

    procedure DeleteOldLoadLine()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
    begin
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gtxtSelectStatement := 'SELECT * FROM To_BTStandardLoadDetail';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation

        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst;
        //     repeat
        //         gautRecordset.Delete;
        //         gautRecordset.Update;
        //         gautRecordset.MoveNext
        //     until gautRecordset.EOF;
        // end; TODO Automation


        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateLoadHeader(pcdeLocationCode: Code[3])
    var
        lintDay: Integer;
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintWeek: Integer;
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Loads...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation
        //
        //lintDay := DATE2DWY(TODAY,1) -1;
        lintDay := 2;
        lintWeek := 1;
        //
        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gtxtSelectStatement := 'SELECT * FROM To_BTStandardLoadHeader WHERE StandardNo = ''' + pcdeLocationCode +
          ''' AND RouteNo = ''' + pcdeLocationCode +
          ''' AND WarehouseNo = ''' + pcdeLocationCode +
          ''' AND Week = ''' + Format(lintWeek) +
          ''' AND Day = ''' + Format(lintDay) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod);
        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('StandardNo').Value := pcdeLocationCode;
        // end; TODO Automation
        // gautRecordset.Fields.Item('RouteNo').Value := pcdeLocationCode;
        // gautRecordset.Fields.Item('WarehouseNo').Value := pcdeLocationCode;
        // gautRecordset.Fields.Item('Week').Value := '1';
        // gautRecordset.Fields.Item('Day').Value := Format(lintDay);
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U';

        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure UpdateLoadDetail(pcdeItem: Code[10]; pcdeBeltekLocation: Code[3]; pdecQty: Decimal)
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
    begin
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gtxtSelectStatement := 'SELECT * FROM To_BTStandardLoadDetail WHERE StandardNo = ''' + pcdeBeltekLocation +
          ''' AND ItemNo = ''' + Format(CopyStr(pcdeItem, 1, 15)) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod);
        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('StandardNo').Value := pcdeBeltekLocation;
        //     gautRecordset.Fields.Item('ItemNo').Value := Format(CopyStr(pcdeItem, 1, 15));
        // end; TODO Automation
        // gautRecordset.Fields.Item('TempQty').Value := Format(pdecQty); TODO Automation
        // gautRecordset.Fields.Item('ImportStatus').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure ProcessBranches()
    var
        lrecCustomer: Record Customer;
        lrecSalespersonMapping: Record "QIX BelTek Salesperson Mapping";
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecCustomer.SetCurrentKey("Search Name");
        lrecCustomer.SetFilter("Search Name", '<>%1', '');
        if lrecCustomer.Find('-') then begin
            gintTotalCount := lrecCustomer.Count;
            gintCount := 0;
            repeat
                if lrecCustomer."Salesperson Code" <> '' then begin
                    lrecSalespersonMapping.SetRange("Salesperson Code", lrecCustomer."Salesperson Code");
                    if lrecSalespersonMapping.Find('-') then begin
                        if lrecSalespersonMapping."Route Admin. Branch Code" <> '' then
                            UpdateBranches(lrecCustomer, lrecSalespersonMapping."Route Admin. Branch Code");
                    end;
                end;
            until lrecCustomer.Next = 0;
            UpdateImportStatus('Branches-Import');
        end;
    end;

    procedure UpdateBranches(precCustomer: Record Customer; pcdeBranch: Code[10])
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
    begin
        gintCount += 1;
        gdlgWindow.Update(2, 'Branches...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gtxtSelectStatement := 'SELECT * FROM To_BTCustomerBranches WHERE CustomerNo = '''
                               + Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8))
                               + ''' AND BranchNo = ''' + Format(pcdeBranch) + '''';

        // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod);
        // if (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.AddNew;
        //     gautRecordset.Fields.Item('CustomerNo').Value := Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8));
        //     gautRecordset.Fields.Item('BranchNo').Value := Format(pcdeBranch);
        //     gautRecordset.Fields.Item('ImportStatus').Value := 'U';
        // end; TODO Automation
        //gautRecordset.Fields.Item('ImportStatus').Value := 'U';

        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure ProcessCustomerBalance()
    var
        lrecCustomer: Record Customer;
    begin
        Clear(gintTotalCount);
        Clear(gintCount);
        lrecCustomer.SetCurrentKey("Search Name", "QIX Processed");
        lrecCustomer.SetFilter("Search Name", '<>%1', '');
        //
        //lrecCustomer.SETRANGE("No.",'C00001');
        //
        //lrecCustomer.SETFILTER(Processed,'%1',FALSE);
        if lrecCustomer.Find('-') then begin
            gintTotalCount := lrecCustomer.Count;
            gintCount := 0;
            repeat
                UpdateCustomerBalance(lrecCustomer);
            until lrecCustomer.Next = 0;
            //UpdateImportStatus('Customers-Import');
        end;
    end;

    procedure UpdateCustomerBalance(precCustomer: Record Customer)
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
    begin
        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic

        gintCount += 1;
        gdlgWindow.Update(2, 'Customer Balance...');
        gdlgWindow.Update(3, Round(gintCount / gintTotalCount) * 10000);

        precCustomer.CalcFields("Balance Due (LCY)");
        if precCustomer."Balance Due (LCY)" <> 0 then begin

            /*
            gtxtSelectStatement := 'SELECT * FROM To_BTCustomer WHERE CustomerNo = '''+
                                    FORMAT(COPYSTR(DELCHR(precCustomer."Search Name",'=',''''),1,8))+'''' ;
              gautRecordset.Open(gtxtSelectStatement,gautConnection,lintOpenMethod,lintLockMethod);

            IF NOT (gautRecordset.BOF AND gautRecordset.EOF) THEN BEGIN
              gautRecordset.Fields.Item('ARBalance').Value         := precCustomer."Balance Due (LCY)";
              gautRecordset.Fields.Item('ImportStatus').Value := 'U';
              gautRecordset.Update;
            END;
            */
            gtxtSelectStatement := 'SELECT * FROM BTCustomer WHERE CustomerNo = ''' +
                                    Format(CopyStr(DelChr(precCustomer."Search Name", '=', ''''), 1, 8)) + '''';
            // gautRecordset.Open(gtxtSelectStatement, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation

            // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
            //     gautRecordset.Fields.Item('ARBalance').Value := precCustomer."Balance Due (LCY)"; TODO Automation
            //gautRecordset.Fields.Item('ImportStatus').Value := 'U';
            // gautRecordset.Update; TODO Automation
            // end;

            // gautRecordset.Close; TODO Automation
        end;

    end;
}

