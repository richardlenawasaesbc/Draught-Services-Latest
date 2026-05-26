codeunit 70031 "QIX Miniform Phys.-InvDS"
{
    // QIX01.01.01 03/06/15 1CF_MBE Upgrade to NAV2015
    //                   XMLDOMMgmt codeunit changed to XMLDOMMgt codeunit 6224 "XML DOM Management"
    //                   MiniformMgmt.Initialize parameters changed
    //                     OnRun
    //                   ADCSCommunication.EncodeMiniForm parameters changed
    //                     LOCAL SendForm

    TableNo = "Miniform Header";

    trigger OnRun()
    var
        MiniformMgmt: Codeunit "Miniform Management";
    begin
        //>> QIX01.01.01_MBE Start
        //MiniformMgmt.Initialize(MiniformHeader,Rec,DOMxmlin,ReturnedNode,RootNode,XMLDOMMgmt,ADCSCommunication,LoginID,CurrentCode,
        //StackCode,LocationFilter);
        MiniformMgmt.Initialize(
          MiniformHeader, Rec, DOMxmlin, ReturnedNode,
          RootNode, XMLDOMMgt, ADCSCommunication, ADCSUserId,
          CurrentCode, StackCode, WhseEmpId, LocationFilter);
        //<< QIX01.01.01_MBE End

        if Code <> CurrentCode then
            PrepareData
        else
            ProcessInput;

        Clear(DOMxmlin);
    end;

    var
        Text000: Label 'Function not Found';
        MiniformHeader: Record "Miniform Header";
        ItemJournalLine: Record "Item Journal Line";
        InvSetup: Record "Inventory Setup";
        DOMxmlin: DotNet XmlDocument;
        ReturnedNode: DotNet XmlNode;
        RootNode: DotNet XmlNode;
        XMLDOMMgt: Codeunit "XML DOM Management";
        ADCSCommunication: Codeunit "ADCS Communication";
        ADCSNasStartup: Codeunit "ADCS Management";
        Remark: Text[250];
        LocationFilter: Text[250];
        Text004: Label 'Invalid %1.';
        Text006: Label 'No input Node found';
        Text007: Label 'Record not found';
        Text008: Label 'End of Document';
        Text009: Label 'Qty. does not match';
        CurrentCode: Text[250];
        StackCode: Text[250];
        ActiveInputField: Integer;
        Text012: Label 'No Lines available';
        RecRef: RecordRef;
        ADCSUserId: Text[250];
        WhseEmpId: Text[250];

    local procedure ProcessInput()
    var
        TableNo: Integer;
        RecordId: RecordID;
        FldNo: Integer;
        FuncGroup: Record "Miniform Function Group";
        TextValue: Text[250];
        lrecItemJournalLIne: Record "Item Journal Line";
    begin
        if XMLDOMMgt.FindNode(RootNode, 'Header/Input', ReturnedNode) then
            //>> QIX01.01.01_MBE Start
            //TextValue := ReturnedNode.text
            TextValue := ReturnedNode.InnerText
        //<< QIX01.01.01_MBE End
        else
            Error(Text006);

        Evaluate(TableNo, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'TableNo'));    // Key1 = TableNo
        RecRef.Open(TableNo);
        Evaluate(RecordId, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'RecordID'));   // Key2 = RecordID

        RecRef.Get(RecordId);
        RecRef.SetTable(ItemJournalLine);

        RecRef.GetTable(ItemJournalLine);
        ADCSCommunication.SetRecRef(RecRef);

        FuncGroup.KeyDef := ADCSCommunication.GetFunctionKey(MiniformHeader.Code, TextValue);

        case FuncGroup.KeyDef of
            FuncGroup.KeyDef::Esc:
                ADCSCommunication.RunPreviousMiniform(DOMxmlin);

            FuncGroup.KeyDef::Input:
                begin
                    Evaluate(FldNo, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'FieldID'));

                    case FldNo of
                        ItemJournalLine.FieldNo("Item No."):
                            begin
                                if TextValue <> '' then begin

                                    InvSetup.Get;
                                    InvSetup.TestField("QIX ADCS Journal Template Name");
                                    lrecItemJournalLIne := ItemJournalLine;
                                    ItemJournalLine.Reset;
                                    ItemJournalLine.SetFilter("Journal Template Name", InvSetup."QIX ADCS Journal Template Name");
                                    ItemJournalLine.SetFilter("Journal Batch Name", lrecItemJournalLIne."Journal Batch Name");
                                    ItemJournalLine.SetFilter("Item No.", TextValue);
                                    ItemJournalLine.Find('-');
                                    RecRef.GetTable(ItemJournalLine);
                                    ADCSCommunication.SetRecRef(RecRef);
                                end;
                                if ItemJournalLine."Item No." <> '' then begin
                                    ActiveInputField := 2;
                                end else begin
                                    ActiveInputField := 1;
                                end;
                            end;
                        /*
                        ItemJournalLine.FIELDNO("Qty. (Phys. Inventory)"): BEGIN
                          IF TextValue <> '' THEN BEGIN
                            EVALUATE(ItemJournalLine."Qty. (Phys. Inventory)",TextValue);
                            ItemJournalLine.VALIDATE("Qty. (Phys. Inventory)");
                            ItemJournalLine.MODIFY;
                          END;

                          ItemJournalLine.INIT;
                          RecRef.GETTABLE(ItemJournalLine);
                          ADCSCommunication.SetRecRef(RecRef);

                          ActiveInputField := 1;
                        END;
                        */
                        ItemJournalLine.FieldNo(Quantity):
                            begin
                                if TextValue <> '' then begin
                                    Evaluate(ItemJournalLine."Qty. (Phys. Inventory)", TextValue);
                                    ItemJournalLine.Validate("Qty. (Phys. Inventory)");
                                    ItemJournalLine.Modify;
                                end;

                                ItemJournalLine.Init;
                                RecRef.GetTable(ItemJournalLine);
                                ADCSCommunication.SetRecRef(RecRef);

                                ActiveInputField := 1;
                            end;

                    end;
                end;
        end;

        if not (FuncGroup.KeyDef in [FuncGroup.KeyDef::Esc, FuncGroup.KeyDef::Register]) then
            SendForm(ActiveInputField);

    end;

    local procedure CheckBinNo(InputValue: Text[250])
    begin
        if InputValue = ItemJournalLine."Bin Code" then
            exit;

        Remark := StrSubstNo(Text004, ItemJournalLine.FieldCaption("Bin Code"));
    end;

    local procedure CheckItemNo(InputValue: Text[250])
    var
        ItemIdent: Record "Item Identifier";
    begin
        if InputValue = ItemJournalLine."Item No." then
            exit;

        if not ItemIdent.Get(InputValue) then
            Remark := StrSubstNo(Text004, ItemIdent.FieldCaption(Code));

        if ItemIdent."Item No." <> ItemJournalLine."Item No." then
            Remark := StrSubstNo(Text004, ItemIdent.FieldCaption(Code));

        if ((ItemIdent."Variant Code" <> '') and (ItemIdent."Variant Code" <> ItemJournalLine."Variant Code")) then
            Remark := StrSubstNo(Text004, ItemIdent.FieldCaption(Code));

        if ((ItemIdent."Unit of Measure Code" <> '') and (ItemIdent."Unit of Measure Code" <> ItemJournalLine."Unit of Measure Code"))
        then
            Remark := StrSubstNo(Text004, ItemIdent.FieldCaption(Code));
    end;

    local procedure PrepareData()
    var
        TableNo: Integer;
        RecordId: RecordID;
        ItemJournalBatch: Record "Item Journal Batch";
        lrecItemJournalLine: Record "Item Journal Line";
    begin
        XMLDOMMgt.FindNode(RootNode, 'Header/Input', ReturnedNode);

        Evaluate(TableNo, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'TableNo'));
        RecRef.Open(TableNo);
        Evaluate(RecordId, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'RecordID'));
        if RecRef.Get(RecordId) then begin
            RecRef.SetTable(ItemJournalBatch);
            ItemJournalLine.SetRange("Journal Template Name", ItemJournalBatch."Journal Template Name");
            ItemJournalLine.SetRange("Journal Batch Name", ItemJournalBatch.Name);
            if not ItemJournalLine.Find('-') then begin
                ADCSNasStartup.SendError(Text012);
                exit;
            end;
            ItemJournalLine.Init;
            RecRef.GetTable(ItemJournalLine);
            ADCSCommunication.SetRecRef(RecRef);
            ActiveInputField := 1;
            SendForm(ActiveInputField);
        end else
            Error(Text007);
    end;

    local procedure SendForm(InputField: Integer)
    begin
        // Prepare Miniform
        //>> QIX01.01.01_MBE Start
        //ADCSCommunication.EncodeMiniForm(MiniformHeader,StackCode,DOMxmlin,InputField,Remark,LoginID);
        ADCSCommunication.EncodeMiniForm(MiniformHeader, StackCode, DOMxmlin, InputField, Remark, ADCSUserId);
        //<< QIX01.01.01_MBE End
        ADCSCommunication.GetReturnXML(DOMxmlin);
        ADCSNasStartup.SendXMLReply(DOMxmlin);
    end;

}

