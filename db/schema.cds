namespace my.loja;

using { cuid, managed } from '@sap/cds/common';

context enums {
    type UnidadeMedida : String(2) enum {
        UN;
        KG;
        G;
        L;
        ML;
        CX;
        PC;
    };

    type SatusPedido : String(10) enum {
        ABERTO;
        APROVADO;
        PENDENTE;
        CANCELADO;
    };
    
}

context dados_mestre{
    entity Material : cuid, managed {
         codigo : String(10);
        descricao   : String(255);
        precoBase  : Decimal(15,2);
        unidade    : enums.UnidadeMedida;
        ativo      : Boolean default true; 
    }

    entity Funcionario : cuid, managed {
        maticula : String(20);
        nome     : String(120);
        email    : String(120); 
        ativo    : Boolean default true; 
    }

    entity Locais : cuid, managed {
        codigo : String(10);
        descricao   : String(255);
        ativo      : Boolean default true; 
    }
}

context dados_transacionais {
    entity PedidoHeader : cuid, managed {
        numeroPedido : String(20);
        cliente      : String(120);
        valorTotal   : Decimal(15,2);
        status       : enums.SatusPedido default 'ABERTO';
        funcionario  : Association to dados_mestre.Funcionario;
        itens        : Composition of many PedidoItem on itens.pedido = $self;
    }

    entity PedidoItem : managed {
        key pedido       : Association to PedidoHeader;
        key item         : Integer;
            material     : Association to dados_mestre.Material;
            local        : Association to dados_mestre.Locais;
            quantidade   : Decimal(15,2);
            precoUnitario: Decimal(15,2);
            valorTotal   : Decimal(15,2);
            precDescon   : Decimal(15,2);
        
    }
}

context estoque {
    entity Estoque : managed {
        key material : Association to dados_mestre.Material;
        key local    : Association to dados_mestre.Locais;
            saldo: Decimal(3,2);
    }

    view Reservas as 
        select from dados_transacionais.PedidoHeader as header
         inner join dados_transacionais.PedidoItem as item
            on item.pedido = header.ID
         left join dados_mestre.Material as mat 
            on mat.ID = item.material
            {
                // key item.local.local as local,
                key item.material.codigo as material,
                    mat.descricao as descricaoMaterial,
                    sum(item.quantidade) as quantidade: Decimal(15,3)
            }
}