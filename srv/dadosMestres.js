const cds = require('@sap/cds');
const { SELECT } = require('@sap/cds/lib/ql/cds-ql');

module.exports = class DadosMestres extends cds.ApplicationService { init() {

  const { Materiais, Funcionario } = cds.entities('DadosMestres')

  this.before (['CREATE', 'UPDATE'], Materiais, async (req) => {
   const oData = req.data;
   if(!oData.codigo){
    return req.error(400, 'Preencher dados obrigatórios')
   }
   const oJaexiste = await SELECT.one.from(Materiais).where({codigo: oData.codigo});
   if(oJaexiste){
    req.error(400, "Código de Material já existente")
   }
  })

  // this.after ('READ', Materiais, async (materiais, req) => {
  //   console.log('After READ Materiais', materiais)
  // })
  // this.before (['CREATE', 'UPDATE'], Funcionario, async (req) => {
  //   console.log('Before CREATE/UPDATE Funcionario', req.data)
  // })
  // this.after ('READ', Funcionario, async (funcionario, req) => {
  //   console.log('After READ Funcionario', funcionario)
  // })


  return super.init()
}}
