codeunit 70016 "QIX Beltek Import"
{
    // 
    // IB90-0017
    //  20111101 - During Beltek Upgrade, Tax Group No. was discovered to not be on Beltek system and not used
    //           - Will assume a tax group no of ZERO only and comment out the mapping


    trigger OnRun()
    begin
        if not Confirm(gtxt0001, true) then
            Error(gconError0001);

        grecIntegrationSetup.Get();

        SetConstants;

        OpenConnection;
        //Done
        if grecIntegrationSetup."Import Inventory Balance" then  //From_BTInventory
                                                                 //Informational
            ImportInventory;

        //Done
        if grecIntegrationSetup."Import Invoices" then  //From_BTHeader,From_BTDetail,From_BTSignature(eventually)
                                                        //Will Make Orders or Invoices
            ImportInvoices;

        //Done
        if grecIntegrationSetup."Import Purchase Orders" then //From_BTPurchaseOrderHeader,From_BTPurchaseOrderDetail
                                                              //Will Make Item Adjusmtents or Transfer Order
            ImportPO;

        //CHANGE TO DO IT PER LINE IN DETAIL TABLE
        if grecIntegrationSetup."Import Payments" then  //From_BTPaymentHeader,From_BTPaymentDetail,From_BTPaymentChecks
                                                        //Informational
            ImportPayments;

        //Done
        if grecIntegrationSetup."Import Transfers" then  //From_BTTransfers
                                                         //Will make Item Adjusments
            ImportTransfers;

        //Done
        if grecIntegrationSetup."Import GRNs" then  //From_BTGRNHeader,From_BTGRNDetail
                                                    //Will apply to existing Transfer Orders
            ImportGRN;

        if grecIntegrationSetup."Import Signatures" then
            ImportSignature;

        CloseConnection;
    end;

    var
        // gautConnection: Automation; TODO Automation
        // gautRecordset: Automation; TODO Automation
        // gautHdrRecord: Automation; TODO Automation
        // gautADOStream: Automation; TODO Automation
        // gautADOStream1: Automation; TODO Automation
        gdlgWindow: Dialog;
        Text0000: Label '<Beltek result ...>';
        Text0001: Label '<    > There was nothing to import.>';
        Text0002: Label '    > There are some exceptions. Login to Beltek to fix.';
        Text0003: Label '    > A total of ';
        Text0004: Label ' customer(s) have been exported.';
        Text0005: Label ' items(s) have been exported.';
        Text0006: Label ' inventory balance(s) have been exported.';
        Text0007: Label 'Route Administrator Integration completed successfully.';
        gtxtSelectStatement: Text[200];
        grecIntegrationSetup: Record "QIX Integration Setup";
        gintTotalCustomers: Integer;
        gintTotalItems: Integer;
        gintTotalItemBalance: Integer;
        gintCustomer: Integer;
        gintItem: Integer;
        gintItemBalance: Integer;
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
        gtxt0001: Label 'This will download data from Route Administrator to Navision. Proceed?';
        gconError0001: Label 'Process aborted.';
        gchrApostrophe: Char;

    procedure OpenConnection()
    begin
        // OpenDialg Box
        /*
        gdlgWindow.OPEN('#1##################################\' +
                        'Customer.... @2@@@@@@@@@@@@@@@@@@@@@\' +
                        'Item.........@3@@@@@@@@@@@@@@@@@@@@@\' +
                        'Inventory Balance.@4@@@@@@@@@@@@@@@@\' +
                        'Aged AR .....@5@@@@@@@@@@@@@@@@@@@@@');
        
        gdlgWindow.UPDATE(1,'Open Connection ....');
        */
        gdlgWindow.Open('#1##################################\');
        gdlgWindow.Update(1, 'Open Connection ....');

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
        // Clear(gautADOStream); TODO Automation
        // Clear(gautADOStream1); TODO Automation
        // Create(gautConnection, true, true); TODO Automation
        // Create(gautRecordset, true, true); TODO Automation
        // Create(gautHdrRecord, true, true); TODO Automation
        //
        // Create(gautADOStream, true, true); TODO Automation
        // Create(gautADOStream1, true, true); TODO Automation
        //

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

        if (gintTotalCustomers = 0) and
           (gintTotalItems = 0) and
           (gintItemBalance = 0) and
           (gintARAging = 0)
        then
            gtxtMessage[2] := Text0001
        else
            gtxtMessage[2] := Text0007;

        if gintCustomer > 0 then
            gtxtMessage[4] := Text0003 + Format(gintCustomer) + Text0004;

        if gintItem > 0 then
            gtxtMessage[5] := Text0003 + Format(gintItem) + Text0005;

        if gintItemBalance > 0 then
            gtxtMessage[6] := Text0003 + Format(gintItemBalance) + Text0006;

        if gintARAging > 0 then
            gtxtMessage[7] := Text0003 + Format(gintARAging) + Text0008;

        CompressArray(gtxtMessage);

        /*
        MESSAGE('%1\=====================================\\%2\%3\%4\%5\%6\%7',gtxtMessage[1],gtxtMessage[2],gtxtMessage[3],gtxtMessage[4],
                                                               gtxtMessage[5],gtxtMessage[6],gtxtMessage[7]);
        */
        //
        Message('%1', Text0007);
        //

        ClearAll;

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
        // end; 

        // gautRecordset.Fields.Item('Status').Value := 'U'; TODO Automation
        // gautRecordset.Update; TODO Automation

        // gautRecordset.Close; TODO Automation
    end;

    procedure ImportSignature()
    var
        ltxtSQLStmt: Text[1000];
        lvarSQLValue: Variant;
        lintCounter: Integer;
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintCount: Integer;
        lintRecCounter: Integer;
        lrecBeltekSignatures: Record "QIX Beltek Signatures";
        lfleFile: File;
        listInstream: InStream;
        ltxtText: Text[1024];
        lrecIntegrationSetup: Record "QIX Integration Setup";
    begin
        lrecIntegrationSetup.Get;
        lrecIntegrationSetup.TestField("Signature File Path");

        // if gautRecordset.State = 1 then 
        //     gautRecordset.Close; TODO Automation


        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        lintRecCounter := 0;
        //ltxtSQLStmt := 'SELECT * FROM From_BTSignature';
        ltxtSQLStmt := 'SELECT * FROM From_BTSignature WHERE ImportStatus = ''' + 'U' + '''';

        // gautRecordset.Open(ltxtSQLStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst; TODO Automation

        //repeat
        //
        lrecBeltekSignatures.Init;
        Clear(lrecBeltekSignatures);

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('InvoiceNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekSignatures."Invoice No." := lvarSQLValue;

        lrecBeltekSignatures.Insert;

        //Signatures
        //
        // if gautRecordset.Fields.Item('CustomerSignature').ActualSize <> 0 then begin 
        //     gautADOStream.Type := 1;// 1 = Binary
        //     gautADOStream.Open; TODO Automation
        //     gautADOStream.Write(gautRecordset.Fields.Item('CustomerSignature').Value);
        //gautADOStream.SaveToFile('c:\tmp.bmp',2); //2 = SaveCreateOverWrite
        //lrecBeltekSignatures."Customer Signature".IMPORT('c:\tmp.bmp');
        // gautADOStream.SaveToFile(lrecIntegrationSetup."Signature File Path" + 'tmp.bmp', 2); //2 = SaveCreateOverWrite 
        // lrecBeltekSignatures."Customer Signature".Import(lrecIntegrationSetup."Signature File Path" + 'tmp.bmp');
        // gautADOStream.Close;
        // end;


        // if gautRecordset.Fields.Item('SalesRepSignature').ActualSize <> 0 then begin
        //     gautADOStream1.Type := 1;// 1 = Binary
        //     gautADOStream1.Open; TODO Automation
        //     gautADOStream1.Write(gautRecordset.Fields.Item('SalesRepSignature').Value); 
        //gautADOStream1.SaveToFile('c:\tmp2.bmp',2); //2 = SaveCreateOverWrite
        //lrecBeltekSignatures."Sales Signature".IMPORT('c:\tmp2.bmp');
        // gautADOStream.SaveToFile(lrecIntegrationSetup."Signature File Path" + 'tmp2.bmp', 2); //2 = SaveCreateOverWrite
        // lrecBeltekSignatures."Sales Signature".Import(lrecIntegrationSetup."Signature File Path" + 'tmp2.bmp'); 
        // gautADOStream1.Close;
        // end;
        //

        if lrecBeltekSignatures.Modify then begin
            //Update Table
            // gautRecordset.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;

        //
        // gautRecordset.MoveNext; TODO Automation
        // until gautRecordset.EOF; TODO Automation
        //end;
    end;

    procedure SetConstants()
    begin
        gchrApostrophe := ''''
    end;

    procedure ImportInventory()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintRecCounter: Integer;
        lintLineRecCounter: Integer;
        ltxtSqlStmt: Text[250];
        // lautRecordSet: Automation; TODO Automation
        lrecBeltekInvoiceHdr: Record "QIX Beltek Invoice Header";
        lvarSQLValue: Variant;
        lrecBeltekInventory: Record "QIX Beltek Inventory";
        lrecItem: Record Item;
        lrecResource: Record Resource;
    begin
        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        lintRecCounter := 0;
        lintLineRecCounter := 0;
        ltxtSqlStmt := 'SELECT * FROM BTAccountingInterfaceTrigger WHERE Name = ''' + 'Inventory Balance-Export' +
                        ''' AND Status = ''' + 'U' + '''';
        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     if gautRecordset.State = 1 then
        //         gautRecordset.Close; TODO Automation
        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
                             //ltxtSqlStmt := 'SELECT * FROM From_BTInventory WHERE ImportStatus = '''+'U'+'''';
        ltxtSqlStmt := 'SELECT * FROM From_BTInventory';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst;
        //repeat
        lintRecCounter += 1;
        lrecBeltekInventory.Init;
        Clear(lrecBeltekInventory);


        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('WarehouseNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInventory."Warehouse No." := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('ItemNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInventory."Item No." := lvarSQLValue;

        //
        if lrecItem.Get(lrecBeltekInventory."Item No.") then
            lrecBeltekInventory.Description := lrecItem.Description
        else
            if lrecResource.Get(lrecBeltekInventory."Item No.") then
                lrecBeltekInventory.Description := lrecResource.Name
            else
                lrecBeltekInventory.Description := '';
        //

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('QtyOnHand').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInventory."Qty. on Hand" := lvarSQLValue;

        if lrecBeltekInventory.Insert then begin
            //Update Table
            // gautRecordset.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;

        // gautRecordset.MoveNext; TODO Automation
        // until gautRecordset.EOF; TODO Automation
        //end;
        //end;
    end;

    procedure ImportInvoices()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintRecCounter: Integer;
        lintLineRecCounter: Integer;
        ltxtSqlStmt: Text[250];
        // lautRecordSet: Automation; TODO Automation
        lrecBeltekInvoiceHdr: Record "QIX Beltek Invoice Header";
        lvarSQLValue: Variant;
        lrecBeltekInvoiceLine: Record "QIX Beltek Invoice Line";
        lrecCustomer: Record Customer;
        lrecItem: Record Item;
        lrecResource: Record Resource;
        lvarSQLValue2: Variant;
        ldecUnitPrice: Decimal;
        ldecDiscountPrice: Decimal;
        lrecRASetup: Record "QIX Integration Setup";
        ltxtString: Text[30];
        ltxtOrigString: Text[30];
    begin
        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        lintRecCounter := 0;
        lintLineRecCounter := 0;
        ltxtSqlStmt := 'SELECT * FROM BTAccountingInterfaceTrigger WHERE Name = ''' + 'Invoices-Export' + ''' AND Status = ''' + 'U' + '''';
        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin

        //     if gautRecordset.State = 1 then
        //         gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        ltxtSqlStmt := 'SELECT * FROM From_BTHeader WHERE ImportStatus = ''' + 'U' + '''';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst;
        //repeat
        lintRecCounter += 1;
        lrecBeltekInvoiceHdr.Init;
        Clear(lrecBeltekInvoiceHdr);


        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('InvoiceNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceHdr."Invoice No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('OrderNo').Value; TODO Automation
        if lvarSQLValue.IsCode then
            lrecBeltekInvoiceHdr."Order No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('PONumber').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceHdr."PO Number" := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('WarehouseNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceHdr."Warehouse No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('RouteNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceHdr."Route No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CustNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceHdr."Customer No." := lvarSQLValue;

        //<AXLEL>
        //Need to remove the mask (99999)
        /*
        lvarSQLValue := gautRecordset.Fields.Item('SalesRepNo').Value;
        IF lvarSQLValue.ISTEXT THEN
          lrecBeltekInvoiceHdr."Sales Rep. No." := lvarSQLValue;
        */
        // lvarSQLValue := gautRecordset.Fields.Item('SalesRepNo').Value; TODO Automation

        lrecRASetup.Get();
        if lrecRASetup."Salesperson Mask" <> 0 then begin
            Clear(ltxtOrigString);
            Clear(ltxtString);
            if lvarSQLValue.IsText then begin
                ltxtOrigString := Format(lvarSQLValue);
                ltxtString := CopyStr(ltxtOrigString, 1, 5);
                if ltxtString = Format(lrecRASetup."Salesperson Mask") then
                    lrecBeltekInvoiceHdr."Sales Rep. No." := CopyStr(ltxtOrigString, 6);
            end;
        end else begin
            if lvarSQLValue.IsText then
                lrecBeltekInvoiceHdr."Sales Rep. No." := lvarSQLValue;
        end;


        //</AXLEL>

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('InvoiceTotal').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceHdr."Invoice Total" := lvarSQLValue
        else
            lrecBeltekInvoiceHdr."Invoice Total" := 0;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('Sales').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceHdr.Sales := lvarSQLValue
        else
            lrecBeltekInvoiceHdr.Sales := 0;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CashAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceHdr."Cash Amount" := lvarSQLValue
        else
            lrecBeltekInvoiceHdr."Cash Amount" := 0;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CheckAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceHdr."Check Amount" := lvarSQLValue
        else
            lrecBeltekInvoiceHdr."Check Amount" := 0;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('Checknumber').Value; TODO Automation
        if lvarSQLValue.IsInteger then
            lrecBeltekInvoiceHdr."Check Number" := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('ChargeAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceHdr."Charge Amount" := lvarSQLValue
        else
            lrecBeltekInvoiceHdr."Charge Amount" := 0;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('DebitAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceHdr."Debit Amount" := lvarSQLValue
        else
            lrecBeltekInvoiceHdr."Debit Amount" := 0;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CreditCardAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceHdr."CC Amount" := lvarSQLValue
        else
            lrecBeltekInvoiceHdr."CC Amount" := 0;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('DateCreated').Value; TODO Automation
        if lvarSQLValue.IsDateTime then
            ConvertDateTime(lvarSQLValue, lrecBeltekInvoiceHdr."Date Created", lrecBeltekInvoiceHdr."Time Created");

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CreatedBy').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceHdr."Created By" := lvarSQLValue;



        //<IB90-0017>
        /*
        //<AXLEL>
        //{
        CLEAR(lvarSQLValue);
        lvarSQLValue := gautRecordset.Fields.Item('GroupNo').Value;
        IF lvarSQLValue.ISINTEGER THEN
          lrecBeltekInvoiceHdr."Tax Group No." := lvarSQLValue;
        //}
        //</AXLEL>
        */

        //  Default to ZERO mapping
        lrecBeltekInvoiceHdr."Tax Group No." := 0;
        //</IB90-0017>



        if lrecBeltekInvoiceHdr.Insert then begin
            //Update Table
            // gautRecordset.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;

        //-- Get all records from the SQL table
        // Clear(lautRecordSet); TODO Automation
        // Create(lautRecordSet, true, true); TODO Automation
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
                             // ltxtSqlStmt := 'SELECT * FROM From_BTDetail WHERE InvoiceNo = ''' + Format(gautRecordset.Fields.Item('InvoiceNo').Value)
                             // + ''' AND ImportStatus = ''' + 'U' + ''''; TODO Automation

        // lautRecordSet.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (lautRecordSet.BOF and lautRecordSet.EOF) then begin
        //     lautRecordSet.MoveFirst; TODO Automation
        //repeat
        lintLineRecCounter += 1;

        lrecBeltekInvoiceLine.Init;
        Clear(lrecBeltekInvoiceLine);

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('InvoiceNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceLine."Invoice No" := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('OrderLine').Value; TODO Automation
        if lvarSQLValue.IsInteger then
            lrecBeltekInvoiceLine."Line No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('CustNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceLine."Customer No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('ItemNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekInvoiceLine."Item No." := lvarSQLValue;

        //
        if lrecItem.Get(lrecBeltekInvoiceLine."Item No.") then
            lrecBeltekInvoiceLine.Description := lrecItem.Description
        else
            if lrecResource.Get(lrecBeltekInvoiceLine."Item No.") then
                lrecBeltekInvoiceLine.Description := lrecResource.Name
            else
                lrecBeltekInvoiceLine.Description := '';
        //


        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('Qty').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekInvoiceLine.Quantity := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('ListPrice').Value; TODO Automation
        Clear(lvarSQLValue2);
        // lvarSQLValue2 := lautRecordSet.Fields.Item('DiscountValue').Value; TODO Automation

        if (lvarSQLValue.IsDecimal) and (lvarSQLValue2.IsDecimal) then begin
            //lrecBeltekInvoiceLine."Unit Price" := lvarSQLValue;
            ldecUnitPrice := lvarSQLValue;
            ldecDiscountPrice := lvarSQLValue2;
            lrecBeltekInvoiceLine."Unit Price" := ldecUnitPrice - ldecDiscountPrice;
        end;
        //
        /*
        IF lrecBeltekInvoiceLine."Unit Price" = 0 THEN BEGIN
          CLEAR(lvarSQLValue);
          lvarSQLValue := lautRecordSet.Fields.Item('DiscountValue').Value;
          IF lvarSQLValue.ISDECIMAL THEN
            lrecBeltekInvoiceLine."Unit Price" := lvarSQLValue;
          lrecBeltekInvoiceLine."Unit Price" := ABS(lrecBeltekInvoiceLine."Unit Price");
        END;
        */
        //

        if lrecBeltekInvoiceLine.Insert then begin
            // lautRecordSet.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;
        // lautRecordSet.MoveNext; TODO Automation
        // until lautRecordSet.EOF; TODO Automation
        //end;

        // gautRecordset.MoveNext; TODO Automation
        // until gautRecordset.EOF; TODO Automation
        //end;
        //end;


        //MESSAGE('Records %1, Lines %2',lintRecCounter,lintLineRecCounter);

    end;

    procedure ImportPO()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintRecCounter: Integer;
        lintLineRecCounter: Integer;
        ltxtSqlStmt: Text[250];
        // lautRecordSet: Automation; TODO Automation
        lrecBeltekPurchaseHdr: Record "QIX Beltek Purchase Header";
        lvarSQLValue: Variant;
        lrecBeltekPurchaseLine: Record "QIX Beltek Purchase Line";
        lrecItem: Record Item;
        lrecResource: Record Resource;
    begin
        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        lintRecCounter := 0;
        lintLineRecCounter := 0;
        ltxtSqlStmt := 'SELECT * FROM BTAccountingInterfaceTrigger WHERE Name = ''' + 'Purchase Orders-Export' + ''' AND Status = ''' + 'U' + '''';
        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     if gautRecordset.State = 1 then
        //         gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        ltxtSqlStmt := 'SELECT * FROM From_BTPurchaseOrderHeader WHERE ImportStatus = ''' + 'U' + '''';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst; TODO Automation
        //repeat
        lintRecCounter += 1;
        lrecBeltekPurchaseHdr.Init;
        Clear(lrecBeltekPurchaseHdr);


        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('PurchaseOrderNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPurchaseHdr."PO No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('RouteNo').Value; TODO Automation
        if lvarSQLValue.IsCode then
            lrecBeltekPurchaseHdr."Route No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('WarehouseNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPurchaseHdr."Warehouse No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('SupplierNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPurchaseHdr."Supplier No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('SupplierRef').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPurchaseHdr."Supplier Reference No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('TransDateTime').Value; TODO Automation
        if lvarSQLValue.IsDateTime then
            ConvertDateTime(lvarSQLValue, lrecBeltekPurchaseHdr.Date, lrecBeltekPurchaseHdr.Time);

        if lrecBeltekPurchaseHdr.Insert then begin
            //Update Table
            // gautRecordset.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;

        //-- Get all records from the SQL table
        // Clear(lautRecordSet); TODO Automation
        // Create(lautRecordSet, true, true); TODO Automation
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
                             // ltxtSqlStmt := 'SELECT * FROM From_BTPurchaseOrderDetail WHERE PurchaseOrderNo = '''
                             //                + Format(gautRecordset.Fields.Item('PurchaseOrderNo').Value)
                             //                + ''' AND ImportStatus = ''' + 'U' + ''''; TODO Automation

        // lautRecordSet.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod);
        // if not (lautRecordSet.BOF and lautRecordSet.EOF) then begin
        //     lautRecordSet.MoveFirst; TODO Automation
        //repeat
        lintLineRecCounter += 1;

        lrecBeltekPurchaseLine.Init;
        Clear(lrecBeltekPurchaseLine);

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('PurchaseOrderNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPurchaseLine."PO No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('ItemNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPurchaseLine."Item No." := lvarSQLValue;

        //
        if lrecItem.Get(lrecBeltekPurchaseLine."Item No.") then
            lrecBeltekPurchaseLine.Description := lrecItem.Description
        else
            if lrecResource.Get(lrecBeltekPurchaseLine."Item No.") then
                lrecBeltekPurchaseLine.Description := lrecResource.Name
            else
                lrecBeltekPurchaseLine.Description := '';
        //

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('UnitQty').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekPurchaseLine.Quantity := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('UnitPrice').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekPurchaseLine.Price := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('Extension').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekPurchaseLine.Amount := lvarSQLValue;


        if lrecBeltekPurchaseLine.Insert then begin
            // lautRecordSet.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;
        // lautRecordSet.MoveNext; TODO Automation
        // until lautRecordSet.EOF; TODO Automation
        //end;

        // gautRecordset.MoveNext; TODO Automation
        // until gautRecordset.EOF; TODO Automation
        //end;
        //end;
    end;

    procedure ImportPayments()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintRecCounter: Integer;
        lintLineRecCounter: Integer;
        ltxtSqlStmt: Text[250];
        // lautRecordSet: Automation; TODO Automation
        lrecBeltekInvoiceHdr: Record "QIX Beltek Invoice Header";
        lvarSQLValue: Variant;
        lrecBeltekPayments: Record "QIX Beltek Payments";
        ltmeDummyVar: Time;
    begin
        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        lintRecCounter := 0;
        lintLineRecCounter := 0;
        ltxtSqlStmt := 'SELECT * FROM BTAccountingInterfaceTrigger WHERE Name = ''' + 'Payments' +
                        ''' AND Status = ''' + 'U' + '''';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     if gautRecordset.State = 1 then
        //         gautRecordset.Close; TODO Automation
        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        ltxtSqlStmt := 'SELECT * FROM From_BTPaymentDetail WHERE ImportStatus = ''' + 'U' + '''';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst; TODO Automation
        //repeat
        lintRecCounter += 1;
        lrecBeltekPayments.Init;
        Clear(lrecBeltekPayments);


        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('Receipt').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPayments."Receipt No." := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('InvoiceNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPayments."Invoice No." := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CashAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekPayments."Cash Amount" := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CheckAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekPayments."Cheque Amount" := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('DebitAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekPayments."Debit Amount" := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('CreditCardAmount').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekPayments."Credit Card Amount" := lvarSQLValue;

        /*
        //-- Bring in SQL Values into Record
        CLEAR(lvarSQLValue);
        lvarSQLValue := gautRecordset.Fields.Item('DateCreated').Value;
        IF lvarSQLValue.ISDATETIME THEN
          ConvertDateTime(lvarSQLValue,lrecBeltekPayments."Date Created",ltmeDummyVar);
        */


        //Cheque Number
        //-- Get all records from the SQL table
        // Clear(lautRecordSet); TODO Automation
        // Create(lautRecordSet, true, true); TODO Automation
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
                             // ltxtSqlStmt := 'SELECT * FROM From_BTPaymentChecks WHERE Receipt = ''' + Format(gautRecordset.Fields.Item('Receipt').Value)
                             // + ''' AND ImportStatus = ''' + 'U' + ''''; TODO Automation

        // lautRecordSet.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (lautRecordSet.BOF and lautRecordSet.EOF) then begin
        //     lautRecordSet.MoveFirst; TODO Automation
        //repeat

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('CheckNumber').Value; TODO Automation
        if lvarSQLValue.IsInteger then
            lrecBeltekPayments."Cheque No." := Format(lvarSQLValue);
        //     lautRecordSet.MoveNext; TODO Automation
        // until lautRecordSet.EOF; TODO Automation
        //end;

        //Route and Customer No.
        //-- Get all records from the SQL table
        // Clear(lautRecordSet); TODO Automation
        // Create(lautRecordSet, true, true); TODO Automation
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
                             // ltxtSqlStmt := 'SELECT * FROM From_BTPaymentHeader WHERE Receipt = ''' + Format(gautRecordset.Fields.Item('Receipt').Value)
                             // + ''''; TODO Automation

        // lautRecordSet.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (lautRecordSet.BOF and lautRecordSet.EOF) then begin
        //     lautRecordSet.MoveFirst; TODO Automation
        //repeat

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('RouteNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPayments."Route No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('CustomerNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekPayments."Customer No." := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('DateCreated').Value; TODO Automation
        if lvarSQLValue.IsDateTime then
            ConvertDateTime(lvarSQLValue, lrecBeltekPayments."Date Created", ltmeDummyVar);

        //     lautRecordSet.MoveNext; TODO Automation
        // until lautRecordSet.EOF; TODO Automation
        //end;


        if lrecBeltekPayments.Insert then begin
            //Update Table
            // gautRecordset.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;

        //     gautRecordset.MoveNext; TODO Automation
        // until gautRecordset.EOF; TODO Automation
        //end;
        //end;

    end;

    procedure ImportTransfers()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintRecCounter: Integer;
        lintLineRecCounter: Integer;
        ltxtSqlStmt: Text[250];
        // lautRecordSet: Automation; TODO Automation
        lrecBeltekInvoiceHdr: Record "QIX Beltek Invoice Header";
        lvarSQLValue: Variant;
        lrecBelTekTransfers: Record "QIX Beltek Transfers";
        lrecItem: Record Item;
        lrecResource: Record Resource;
    begin
        if lrecBelTekTransfers.Find('+') then
            lintRecCounter := lrecBelTekTransfers."Entry No."
        else
            lintRecCounter := 0;

        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        lintLineRecCounter := 0;
        ltxtSqlStmt := 'SELECT * FROM BTAccountingInterfaceTrigger WHERE Name = ''' + 'Transfers' +
                        ''' AND Status = ''' + 'U' + '''';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     if gautRecordset.State = 1 then
        //         gautRecordset.Close; TODO Automation
        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        ltxtSqlStmt := 'SELECT * FROM From_BTTransfers WHERE Type = ''' +
                       'T' +
                       ''' AND TransType = ''' +
                       //'4'+
                       '5' +
                       ''' AND RouteNo IS NOT NULL AND ImportStatus = '''
                       + 'U'
                       + '''';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst; TODO Automation
        //repeat
        lintRecCounter += 1;
        lrecBelTekTransfers.Init;
        Clear(lrecBelTekTransfers);

        lrecBelTekTransfers."Entry No." := lintRecCounter;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('RouteNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBelTekTransfers."Route No." := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('FromWarehouse').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBelTekTransfers."From Location" := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('ToWarehouse').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBelTekTransfers."To Location" := lvarSQLValue;

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('ItemNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBelTekTransfers."Item No." := lvarSQLValue;

        //
        if lrecItem.Get(lrecBelTekTransfers."Item No.") then
            lrecBelTekTransfers.Description := lrecItem.Description
        else
            if lrecResource.Get(lrecBelTekTransfers."Item No.") then
                lrecBelTekTransfers.Description := lrecResource.Name
            else
                lrecBelTekTransfers.Description := '';
        //

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('Qty').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBelTekTransfers."Qty." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('TransDateTime').Value; TODO Automation
        if lvarSQLValue.IsDateTime then
            ConvertDateTime(lvarSQLValue, lrecBelTekTransfers.Date, lrecBelTekTransfers.Time);


        if lrecBelTekTransfers.Insert then begin
            //Update Table
            // gautRecordset.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;

        //     gautRecordset.MoveNext; TODO Automation
        // until gautRecordset.EOF; TODO Automation
        //end;
        //end;
    end;

    procedure ImportGRN()
    var
        lintOpenMethod: Integer;
        lintLockMethod: Integer;
        lintRecCounter: Integer;
        lintLineRecCounter: Integer;
        ltxtSqlStmt: Text[250];
        // lautRecordSet: Automation; TODO Automation
        lrecBeltekGRNHdr: Record "QIX Beltek GRN Header";
        lvarSQLValue: Variant;
        lrecBeltekGRNLine: Record "QIX Beltek GRN Line";
        ltmeDummyVar: Time;
        lrecItem: Record Item;
        lrecResource: Record Resource;
    begin
        //First See if there are even records to import
        // if gautRecordset.State = 1 then
        //     gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        lintRecCounter := 0;
        lintLineRecCounter := 0;
        ltxtSqlStmt := 'SELECT * FROM BTAccountingInterfaceTrigger WHERE Name = ''' + 'GRNs' + ''' AND Status = ''' + 'U' + '''';
        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     if gautRecordset.State = 1 then
        //         gautRecordset.Close; TODO Automation

        //-- Get all records from the SQL table
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
        ltxtSqlStmt := 'SELECT * FROM From_BTGRNHeader WHERE ImportStatus = ''' + 'U' + '''';

        // gautRecordset.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (gautRecordset.BOF and gautRecordset.EOF) then begin
        //     gautRecordset.MoveFirst; TODO Automation
        //repeat
        lintRecCounter += 1;
        lrecBeltekGRNHdr.Init;
        Clear(lrecBeltekGRNHdr);

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('GRNNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNHdr."GRN No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('PurchaseOrderNo').Value; TODO Automation
        //IF lvarSQLValue.ISCODE THEN
        if lvarSQLValue.IsText then
            lrecBeltekGRNHdr."Purchase Order No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('OrderDate').Value; TODO Automation
        if lvarSQLValue.IsDateTime then
            ConvertDateTime(lvarSQLValue, lrecBeltekGRNHdr."Order Date", ltmeDummyVar);

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('DeliveryDate').Value; TODO Automation
        if lvarSQLValue.IsDateTime then
            ConvertDateTime(lvarSQLValue, lrecBeltekGRNHdr."Delivery Date", ltmeDummyVar);

        Clear(lvarSQLValue);
        // lvarSQLValue := gautRecordset.Fields.Item('RouteNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNHdr."Route No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('WarehouseNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNHdr."Warehouse No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('SupplierNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNHdr."Supplier No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('SupplierReferenceNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNHdr."Supplier Reference No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('ReferenceNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNHdr."Reference No." := lvarSQLValue;

        // lvarSQLValue := gautRecordset.Fields.Item('Total').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekGRNHdr.Total := lvarSQLValue
        else
            lrecBeltekGRNHdr.Total := 0;

        // lvarSQLValue := gautRecordset.Fields.Item('PurchaseInvoiceNo').Value; TODO Automation
        if lvarSQLValue.IsCode then
            lrecBeltekGRNHdr."Purchase Invoice No." := lvarSQLValue;

        if lrecBeltekGRNHdr.Insert then begin
            //Update Table
            // gautRecordset.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;

        //-- Get all records from the SQL table
        // Clear(lautRecordSet); TODO Automation
        // Create(lautRecordSet, true, true); TODO Automation
        lintOpenMethod := 1; // 1=adOpenKeyset; 2=adOpenDynamic; 3= adOpenStatic
        lintLockMethod := 3; // 1=dLockreadonly; 2=adLockPessimistic; 3=adLockOptimistic; 4=adLockBatchOptimistic
                             // ltxtSqlStmt := 'SELECT * FROM From_BTGRNDetail WHERE GRNNo = ''' + Format(gautRecordset.Fields.Item('GRNNo').Value)
                             // + ''' AND ImportStatus = ''' + 'U' + ''''; TODO Automation

        // lautRecordSet.Open(ltxtSqlStmt, gautConnection, lintOpenMethod, lintLockMethod); TODO Automation
        // if not (lautRecordSet.BOF and lautRecordSet.EOF) then begin
        //     lautRecordSet.MoveFirst; TODO Automation
        //repeat
        lintLineRecCounter += 1;

        lrecBeltekGRNLine.Init;
        Clear(lrecBeltekGRNLine);

        //-- Bring in SQL Values into Record
        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('GRNNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNLine."GRN No." := lvarSQLValue;

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('ItemNo').Value; TODO Automation
        if lvarSQLValue.IsText then
            lrecBeltekGRNLine."Item No." := lvarSQLValue;

        //
        if lrecItem.Get(lrecBeltekGRNLine."Item No.") then
            lrecBeltekGRNLine.Description := lrecItem.Description
        else
            if lrecResource.Get(lrecBeltekGRNLine."Item No.") then
                lrecBeltekGRNLine.Description := lrecResource.Name
            else
                lrecBeltekGRNLine.Description := '';
        //

        Clear(lvarSQLValue);
        // lvarSQLValue := lautRecordSet.Fields.Item('UnitQty').Value; TODO Automation
        if lvarSQLValue.IsDecimal then
            lrecBeltekGRNLine.Quantity := lvarSQLValue;

        if lrecBeltekGRNLine.Insert then begin
            // lautRecordSet.Fields.Item('ImportStatus').Value := 'P'; TODO Automation
        end;
        //     lautRecordSet.MoveNext; TODO Automation
        // until lautRecordSet.EOF; TODO Automation
        //end;

        //     gautRecordset.MoveNext; TODO Automation
        // until gautRecordset.EOF; TODO Automation
        //end;
        //end;
    end;

    procedure ConvertDateTime(pvarDateTimeIn: Variant; var pdteDate: Date; var ptmeTime: Time)
    var
        lintSpace: Integer;
        lintTempTime: Integer;
    begin
        pdteDate := Variant2Date(pvarDateTimeIn);

        ptmeTime := Variant2Time(pvarDateTimeIn);
    end;
}

