codeunit 50000 "QIX Standard Subscribers"
{
    #region Codeunit - Cust. Entry-Edit 
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Cust. Entry-Edit", 'OnBeforeCustLedgEntryModify', '', false, false)]

    local procedure CustEntryEdit_OnBeforeCustLedgEntryModify(var CustLedgEntry: Record "Cust. Ledger Entry"; FromCustLedgEntry: Record "Cust. Ledger Entry");
    begin
        if CustLedgEntry.Open then begin
            CustLedgEntry."QIX Apply-to Deposit Entry No." := FromCustLedgEntry."QIX Apply-to Deposit Entry No.";
            CustLedgEntry."QIX Apply-to Deposit Amount" := FromCustLedgEntry."QIX Apply-to Deposit Amount";
            CustLedgEntry."QIX Update Posted Invoice" := FromCustLedgEntry."QIX Update Posted Invoice";
        end;
    end;
    #endregion

    #region Codeunit - Gen. Jnl.-Apply
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Apply", 'OnBeforeRun', '', false, false)]

    local procedure GenJnlApply_OnBeforeRun(var GenJnlLine: Record "Gen. Journal Line"; var IsHandled: Boolean)
    var
        CDText000: Label 'You do not apply deposits here. ';
        CDText001: Label 'Deposits are applied on Sales Orders.';
    begin
        if GenJnlLine."QIX Deposit" then
            Error(CDText000 +
                CDText001);
    end;
    #endregion

    #region codeunit - Gen. Jnl.-Post Line
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforeInsertDtldCustLedgEntry', '', false, false)]
    local procedure BeforeInsertDtldCustLedgEntry(var DtldCustLedgEntry: Record "Detailed Cust. Ledg. Entry"; GenJournalLine: Record "Gen. Journal Line"; DtldCVLedgEntryBuffer: Record "Detailed CV Ledg. Entry Buffer")
    begin
        //<AXJST00006>
        DtldCustLedgEntry."QIX Reference No." := GenJournalLine."QIX Reference No.";
        //</AXJST00006>
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnCodeOnAfterRunExhangeAccGLJournalLine', '', false, false)]
    local procedure CodeOnAfterRunExhangeAccGLJournalLine(var GenJournalLine: Record "Gen. Journal Line"; Balancing: Boolean)
    begin
        //>> QIX01.01.01_MBE Start
        if GenJournalLine."Account Type" = GenJournalLine."Account Type"::Customer then
            //CD  -  for Cash receipts journal entry
            //gblnCashReceipt := TRUE;  //AXJSTDS00006  //QIX01.01.07CST
            if GenJournalLine."QIX Deposit on Order" then  //QIX01.01.07CST
                GenJournalLine.SetgblnCashReceipt(false)
            else
                GenJournalLine.SetgblnCashReceipt(true)
        //<< QIX01.01.01_MBE End    
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnPostCustOnAfterInitCustLedgEntry', '', false, false)]
    local procedure PostCustOnAfterInitCustLedgEntry(var GenJournalLine: Record "Gen. Journal Line"; var CustLedgEntry: Record "Cust. Ledger Entry"; Cust: Record Customer; CustPostingGr: Record "Customer Posting Group")
    begin
        //<AXJST00006>
        IF GenJournalLine.GetgblnCashReceipt() THEN
            CustLedgEntry."QIX Reference No." := GenJournalLine."External Document No."
        ELSE
            CustLedgEntry."QIX Reference No." := GenJournalLine."QIX Reference No.";
        //</AXJST00006>        
        //CD
        CustLedgEntry."QIX Deposit Correction" := GenJournalLine."QIX Deposit Correction";
        //
        //CD37.02
        CustLedgEntry."QIX Applied Deposit Entry No." := GenJournalLine."QIX Applied Deposit Entry No.";
        //
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforeStartOrContinuePosting', '', false, false)]
    local procedure BeforeStartOrContinuePosting(var GenJnlLine: Record "Gen. Journal Line"; LastDocType: Option " ",Payment,Invoice,"Credit Memo","Finance Charge Memo",Reminder; LastDocNo: Code[20]; LastDate: Date; var NextEntryNo: Integer)
    begin
        if GenJnlLine."Account No." = '' then
            exit;

        //>> QIX01.01.01_MBE Start
        if GenJnlLine."Account Type" = GenJnlLine."Account Type"::Customer then
            //CD -  for GL Deposit receipts entry
            GenJnlLine.SetgblnCashReceipt(false)
        //<< QIX01.01.01_MBE End
    end;
    #endregion


    #region Codeunit - Deposit-Post
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Deposit-Post", 'OnBeforePostedDepositLineInsert', '', false, false)]
    local procedure BeforePostedDepositLineInsert(GenJnlLine: Record "Gen. Journal Line"; var PostedDepositLine: Record "Posted Deposit Line")
    begin
        //>> QIX01.01.01_UIG Start
        PostedDepositLine."QIX Reference No." := GenJnlLine."QIX Reference No.";
        PostedDepositLine."QIX Deposit on Order" := GenJnlLine."QIX Deposit on Order";
        //<< QIX01.01.01_UIG End        
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Deposit-Post", 'OnBeforePostBalancingEntry', '', false, false)]
    local procedure BeforePostBalancingEntry(var GenJnlLine: Record "Gen. Journal Line"; DepositHeader: Record "Deposit Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    begin
        GenJnlLine."QIX Source Document No." := DepositHeader."No.";  //<QIX01.036CST>
    end;
    #endregion

    #region Codeunit - Sales-Post
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnRunOnBeforeCheckTotalInvoiceAmount', '', false, false)]
    local procedure BeforeCheckTotalInvoiceAmount(var SalesHeader: Record "Sales Header")
    var
        DepositCU: Codeunit "QIX Deposit Jnl.-Post Line";
    begin
        //CD
        DepositCU.TestSODepositPost(SalesHeader);
        //

        //<AXJST00004>
        if SalesHeader."QIX Service Type" = SalesHeader."QIX Service Type"::Prepaid then begin
            SalesHeader.TestField("QIX Deposit Entry No.");
        end;
        //</AXJST00004>                
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeSalesInvLineInsert', '', false, false)]
    local procedure BeforeSalesInvLineInsert(var SalesInvLine: Record "Sales Invoice Line"; SalesInvHeader: Record "Sales Invoice Header"; SalesLine: Record "Sales Line"; CommitIsSuppressed: Boolean; var IsHandled: Boolean; PostingSalesLine: Record "Sales Line"; SalesShipmentHeader: Record "Sales Shipment Header"; SalesHeader: Record "Sales Header")
    begin
        //<AXJST00007>
        SalesInvLine."QIX Total Cost ($)" := SalesInvLine.Quantity * SalesInvLine."Unit Cost (LCY)";
        //</AXJST00007>        
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostCustomerEntry', '', false, false)]
    local procedure BeforePostCustomerEntry(var GenJnlLine: Record "Gen. Journal Line"; var SalesHeader: Record "Sales Header"; var TotalSalesLine: Record "Sales Line"; var TotalSalesLineLCY: Record "Sales Line"; CommitIsSuppressed: Boolean; PreviewMode: Boolean; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    var
        CDText002: Label 'The Deposit of %1 is more then the %2 the amount being posted.';
    begin
        //CD
        // "Sales/Purch. (LCY)" := -TotalSalesLineLCY2.Amount;
        // "Profit (LCY)" := -(TotalSalesLineLCY2.Amount - TotalSalesLineLCY2."Unit Cost (LCY)");
        // "Inv. Discount (LCY)" := -TotalSalesLineLCY2."Inv. Discount Amount";
        if SalesHeader."QIX Deposit Amount Applied" <> 0 then
            if -SalesHeader."QIX Deposit Amount Applied" > GenJnlLine."Amount (LCY)" then
                Error(CDText002, -SalesHeader."QIX Deposit Amount Applied", GenJnlLine."Amount (LCY)");

        if GenJnlLine."QIX Deposit Correction" then begin
            GenJnlLine."Sales/Purch. (LCY)" := 0;
            GenJnlLine."Profit (LCY)" := 0;
            GenJnlLine."Inv. Discount (LCY)" := 0;
        end else begin
            GenJnlLine."Sales/Purch. (LCY)" := -TotalSalesLineLCY.Amount;
            GenJnlLine."Profit (LCY)" := -(TotalSalesLineLCY.Amount - TotalSalesLineLCY."Unit Cost (LCY)");
            GenJnlLine."Inv. Discount (LCY)" := -TotalSalesLineLCY."Inv. Discount Amount";
        end;
        GenJnlLine."QIX Deposit Correction" := SalesHeader."QIX Deposit Correction";
        // end DC
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterPostGLAndCustomer', '', false, false)]
    local procedure AfterPostGLAndCustomer(var SalesHeader: Record "Sales Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; TotalSalesLine: Record "Sales Line"; TotalSalesLineLCY: Record "Sales Line"; CommitIsSuppressed: Boolean;
        WhseShptHeader: Record "Warehouse Shipment Header"; WhseShip: Boolean; var TempWhseShptHeader: Record "Warehouse Shipment Header"; var SalesInvHeader: Record "Sales Invoice Header"; var SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        var CustLedgEntry: Record "Cust. Ledger Entry"; var SrcCode: Code[10]; GenJnlLineDocNo: Code[20]; GenJnlLineExtDocNo: Code[35]; var GenJnlLineDocType: Enum "Gen. Journal Document Type")
    var
        SalesMarketingProc: Codeunit "QIX Custom Procedures";
    begin
        //CD
        if SalesHeader.Invoice then
            SalesMarketingProc.SalesPost_PostDeposite(
              SalesHeader,
              SalesInvHeader,
              GenJnlLineDocNo,
              GenJnlLineExtDocNo,
              GenJnlLineDocType,
              SrcCode,
              GenJnlPostLine);
        //CD end
    end;
    #endregion

    #region codeunit - Blanket Sales Order to Order
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blanket Sales Order to Order", 'OnBeforeInsertSalesOrderHeader', '', false, false)]
    local procedure BeforeInsertSalesOrderHeader(var SalesOrderHeader: Record "Sales Header"; var BlanketOrderSalesHeader: Record "Sales Header")
    begin
        //<AXJST00004>
        if SalesOrderHeader."QIX Service Type" = SalesOrderHeader."QIX Service Type"::Prepaid then
            SalesOrderHeader."External Document No." := '';
        //</AXJST00004>        
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blanket Sales Order to Order", 'OnBeforeSalesOrderHeaderModify', '', false, false)]
    local procedure BeforeSalesOrderHeaderModify(var SalesOrderHeader: Record "Sales Header"; BlanketOrderSalesHeader: Record "Sales Header")
    begin
        //<AXJST00004>
        SalesOrderHeader."QIX Blanket Order No." := BlanketOrderSalesHeader."No.";
        //</AXJST00004>
        //<AXJST00020>
        SalesOrderHeader."QIX Installation Code" := BlanketOrderSalesHeader."QIX Installation Code";
        //</AXJST00020>
        //<AXJST00022>
        SalesOrderHeader."QIX Chain Codes" := BlanketOrderSalesHeader."QIX Chain Codes";
        SalesOrderHeader."QIX Service Type" := BlanketOrderSalesHeader."QIX Service Type";
        SalesOrderHeader."QIX Installation Code" := BlanketOrderSalesHeader."QIX Installation Code";
        SalesOrderHeader."QIX Delivery Day" := BlanketOrderSalesHeader."QIX Delivery Day";
        SalesOrderHeader."QIX Frequency" := BlanketOrderSalesHeader."QIX Frequency";
        SalesOrderHeader."QIX Taps" := BlanketOrderSalesHeader."QIX Taps";
        SalesOrderHeader."QIX No. of Stations/Bars" := BlanketOrderSalesHeader."QIX No. of Stations/Bars";
        SalesOrderHeader."QIX Access Time" := BlanketOrderSalesHeader."QIX Access Time";
        //</AXJST000200>        
    end;
    #endregion

    #region codeunit - Copy Document Mgt.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Copy Document Mgt.", 'OnCopySalesDocUpdateHeaderOnBeforeUpdateCustLedgerEntry', '', false, false)]
    local procedure CopySalesDocUpdateHeaderOnBeforeUpdateCustLedgerEntry(var ToSalesHeader: Record "Sales Header"; FromDocType: Option; FromDocNo: Code[20])
    begin
        //<AXVB> - not tag exist. Preventing wrong intialization of deposti related fields in case of copying the header
        ToSalesHeader."QIX Deposit Entry No." := 0;
        ToSalesHeader."QIX Deposit Amount" := 0;
        ToSalesHeader."QIX Deposit Posting Date" := 0D;
        ToSalesHeader."QIX Deposit Document No." := '';
        ToSalesHeader."QIX Deposit Amount Applied" := 0;
        ToSalesHeader."QIX Deposit Correction" := false;
        ToSalesHeader."QIX Deposit Bank Account" := '';
        ToSalesHeader."QIX Deposit Jnl Line No." := 0;
        ToSalesHeader."QIX Deposit Entry Posted" := false;
        //<AXVB>        
    end;
    #endregion

    #region Codeunit - ReportManagement    
    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSubstituteReport', '', false, false)]
    local procedure ReportManagement_OnAfterSubstituteReport(ReportId: Integer; var NewReportId: Integer)
    begin
        Case ReportId of
            Report::"Create Stockkeeping Unit":
                NewReportId := Report::"QIX Create Stockkeeping Unit";
            Report::"Daily Invoicing Report":
                NewReportId := Report::"QIX Daily Invoicing Report";
            Report::"Deposit":
                NewReportId := Report::"QIX Deposit";
            Report::"Item Turnover":
                NewReportId := Report::"QIX Item Turnover";
            Report::"List Price Sheet":
                NewReportId := Report::"QIX List Price Sheet";
            Report::"Sales Order":
                NewReportId := Report::"QIX Sales Order";
        End
    end;
    #endregion

    #region Codeunit - Blnkt Sales Ord. to Ord. (Y/N)
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blnkt Sales Ord. to Ord. (Y/N)", 'OnAfterCreateSalesOrder', '', false, false)]
    local procedure BlnktSalesOrdtoOrdYN_OnAfterCreateSalesOrder(var SalesHeader: Record "Sales Header"; var SkipMessage: Boolean)
    var
        gfrmSalesOrder: Page "Sales Order";
        SalesOrderHeader: Record "Sales Header";
    begin
        //<DS00026>
        //<AXJST00004>
        //PAGE.RUN(42, SalesHeader2);
        //</AXJST00004>
        //gfrmSalesOrder.SETTABLEVIEW(SalesHeader2);
        gfrmSalesOrder.SetRecord(SalesOrderHeader);
        //gfrmSalesOrder.axvbSetFocusOnDeposit;
        gfrmSalesOrder.Run;
        //</DS00026>
    end;
    #endregion

    #region Table - Sales Line
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnAfterUpdateUnitPrice', '', false, false)]
    local procedure AfterUpdateUnitPrice(var SalesLine: Record "Sales Line"; xSalesLine: Record "Sales Line"; CalledByFieldNo: Integer; CurrFieldNo: Integer)
    begin
        //
        SalesLine.Validate("QIX Original Unit Price");
        //
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnBeforeCheckItemAvailable', '', false, false)]
    local procedure BeforeCheckItemAvailable(var SalesLine: Record "Sales Line"; CalledByFieldNo: Integer; var IsHandled: Boolean; CurrentFieldNo: Integer; xSalesLine: Record "Sales Line")
    var
        SalesHeader: Record "Sales Header";
        Currency: Record Currency;
        lrecItem: Record Item;
        ItemCheckAvail: Codeunit "Item-Check Avail.";
    begin
        if SalesLine."Shipment Date" = 0D then begin
            SalesLine.GetSalesHeader(SalesHeader, Currency);
            if SalesHeader."Shipment Date" <> 0D then
                SalesLine.Validate("Shipment Date", SalesHeader."Shipment Date")
            else
                SalesLine.Validate("Shipment Date", WorkDate);
        end;

        if ((CalledByFieldNo = CurrentFieldNo) or (CalledByFieldNo = SalesLine.FieldNo("Shipment Date"))) and GuiAllowed and
           (SalesLine."Document Type" in [SalesLine."Document Type"::Order, SalesLine."Document Type"::Invoice]) and
           (SalesLine.Type = SalesLine.Type::Item) and (SalesLine."No." <> '') and
           (SalesLine."Outstanding Quantity" > 0) and
           (SalesLine."Job Contract Entry No." = 0) and
           not SalesLine."Special Order"
        then begin
            //<AXJST00006>
            //IF ItemCheckAvail.SalesLineCheck(Rec) THEN
            //  ItemCheckAvail.RaiseUpdateInterruptedError;
            lrecItem.Get(SalesLine."No.");
            lrecItem.CalcFields("Assembly BOM");
            if not lrecItem."Assembly BOM" then
                if ItemCheckAvail.SalesLineCheck(SalesLine) then
                    ItemCheckAvail.RaiseUpdateInterruptedError;
            //<AXJST00006> 
        end;

        IsHandled := true;
    end;
    #endregion   

    #region Table - Transfer Line
    [EventSubscriber(ObjectType::Table, Database::"Transfer Line", 'OnAfterInitQtyToShip', '', false, false)]
    local procedure AfterInitQtyToShip(var TransferLine: Record "Transfer Line"; CurrentFieldNo: Integer)
    begin
        TransferLine."Qty. to Ship" := 0;
        TransferLine."Qty. to Ship (Base)" := 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Line", 'OnAfterInitQtyToReceive', '', false, false)]
    local procedure AfterInitQtyToReceive(var TransferLine: Record "Transfer Line"; CurrentFieldNo: Integer)
    begin
        TransferLine."Qty. to Receive" := 0;
        TransferLine."Qty. to Receive (Base)" := 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Line", 'OnBeforeUpdateWithWarehouseShipReceive', '', false, false)]
    local procedure BeforeUpdateWithWarehouseShipReceive(var TransferLine: Record "Transfer Line"; var IsHandled: Boolean)
    begin
        TransferLine.Validate("Qty. to Ship", 0);
        TransferLine.Validate("Qty. to Receive", 0);
        IsHandled := true;
    end;
    #endregion   

    #region Teble - Vendor
    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnBeforeOnInsert', '', false, false)]
    local procedure BeforeOnInsert(var Vendor: Record Vendor; var IsHandled: Boolean)
    var
        lrecCompanyInformation: Record "Company Information";
    begin
        if Vendor."Tax Area Code" = '' then begin
            lrecCompanyInformation.Get();
            Vendor."Tax Area Code" := lrecCompanyInformation."Tax Area Code";
        end;
    end;
    #endregion

    #region Table - Gen. Journal Line 
    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnBeforeLookupAppliesToDocNo', '', false, false)]
    local procedure BeforeLookupAppliesToDocNo(var GenJournalLine: Record "Gen. Journal Line"; var IsHandled: Boolean)
    var
        CDText003: Label 'You do not apply deposits here. \';
        CDText004: Label 'Deposits are applied on Sales Orders.';
    begin
        //CD
        IF GenJournalLine."QIX Deposit" THEN
            ERROR(CDText003 +
                  CDText004);
        //end
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnValidateBalAccountNoOnBeforeAssignValue', '', false, false)]
    local procedure ValidateBalAccountNoOnBeforeAssignValue(var GenJournalLine: Record "Gen. Journal Line"; var xGenJournalLine: Record "Gen. Journal Line")
    var
        BankAcc: Record "Bank Account";
    begin
        if GenJournalLine."Bal. Account Type" <> GenJournalLine."Bal. Account Type"::"Bank Account" then
            exit;

        BankAcc.Get(GenJournalLine."Bal. Account No.");
        if GenJournalLine."Account No." = '' then
            GenJournalLine."Currency Code" := BankAcc."Currency Code";
    end;
    #endregion

    #region Table - Purchase Header
    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnBeforeValidateEmptySellToCustomerAndLocation', '', false, false)]
    local procedure BeforeValidateEmptySellToCustomerAndLocation(var PurchaseHeader: Record "Purchase Header"; Vendor: Record Vendor; var IsHandled: Boolean; var xPurchaseHeader: Record "Purchase Header")
    begin
        if PurchaseHeader."Tax Area Code" = Vendor."Tax Area Code" then
            PurchaseHeader."Tax Area Code" := xPurchaseHeader."Tax Area Code";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnAfterCopyBuyFromVendorFieldsFromVendor', '', false, false)]
    local procedure AfterCopyBuyFromVendorFieldsFromVendor(var PurchaseHeader: Record "Purchase Header"; Vendor: Record Vendor; xPurchaseHeader: Record "Purchase Header")
    begin
        PurchaseHeader."Tax Area Code" := Vendor."Tax Area Code";
    end;
    #endregion

    #region Table - Sales Header
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterCopySellToCustomerAddressFieldsFromCustomer', '', false, false)]
    local procedure AfterCopySellToCustomerAddressFieldsFromCustomer(var SalesHeader: Record "Sales Header"; SellToCustomer: Record Customer; CurrentFieldNo: Integer; var SkipBillToContact: Boolean)
    begin
        //<AXJST00003>
        SalesHeader."QIX Chain Codes" := SellToCustomer."QIX Chain Codes";
        //</AXJST00003>
        //<AXJST00004>
        SalesHeader."QIX Service Type" := SellToCustomer."QIX Service Type";
        //</AXJST00004>
        //<AXMAC00015>
        SalesHeader."QIX License No." := SellToCustomer."Search Name";
        //</AXMAC00015>        
    end;
    #endregion

    #region Table - Bank Account Ledger Entry
    [EventSubscriber(ObjectType::Table, Database::"Bank Account Ledger Entry", 'OnAfterCopyFromGenJnlLine', '', false, false)]
    local procedure BankAccountLedgerEntry_OnAfterCopyFromGenJnlLine(var BankAccountLedgerEntry: Record "Bank Account Ledger Entry"; GenJournalLine: Record "Gen. Journal Line")
    begin
        BankAccountLedgerEntry."QIX Source Document No." := GenJournalLine."QIX Source Document No.";  //<QIX01.036CST>
    end;
    #endregion    

    #region codeunit - "Gen. Jnl.-Post Batch"
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Batch", 'OnAfterPostGenJnlLine', '', false, false)]
    local procedure OnAfterPostGenJnlLine(var GenJournalLine: Record "Gen. Journal Line"; CommitIsSuppressed: Boolean; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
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
                GenJournalLine."System-Created Entry" := true;
                GenJnlPostLine.ContinuePosting(GenJournalLine);
                FinancialManagementProc.GenJnlPostLine_PostCustDeposit(GenJournalLine, GenJnlPostLine);
                GenJnlPostLine.FinishPosting(GenJournalLine);
            end
        end
        else
            if GenJournalLine."QIX Deposit" then begin
                GenJournalLine."System-Created Entry" := true;
                GenJnlPostLine.ContinuePosting(GenJournalLine);
                FinancialManagementProc.GenJnlPostLine_PostCustDeposit(GenJournalLine, GenJnlPostLine);
                GenJnlPostLine.FinishPosting(GenJournalLine);
            end;
        //>> QIX01.01.01_MBE End

    end;
    #endregion
}