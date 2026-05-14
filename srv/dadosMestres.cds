using {my.loja.dados_mestre as dm} from '../db/schema';

service DadosMestres {

    entity Materiais as projection on dm.Material;
     entity Funcionario as projection on dm.Funcionario;
}