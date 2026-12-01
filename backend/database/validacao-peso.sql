-- Regressão do trigger, sem persistir registros. Executar com ON_ERROR_STOP.
BEGIN;
DO $$
DECLARE abr CHAR(14); vet CHAR(11); ani INT; pr INT; a INT; b INT; c INT; atual NUMERIC;
BEGIN
 SELECT CNPJ INTO abr FROM ABRIGO ORDER BY Capacidade DESC LIMIT 1;
 SELECT CPF INTO vet FROM VETERINARIO LIMIT 1;
 INSERT INTO ANIMAL(CNPJ_abrigo, Sexo, Nome, Raca, Castrado, Especie)
 VALUES(abr,'M','Regressão peso','SRD',false,'gato') RETURNING Id INTO ani;
 SELECT Id INTO pr FROM PRONTUARIO WHERE Id_animal=ani;
 INSERT INTO ATENDIMENTO(CPF_veterinario,Id_prontuario,Data,Diagnostico,Tipo,Peso)
 VALUES(vet,pr,CURRENT_DATE,'Teste','consulta',4) RETURNING Id INTO a;
 INSERT INTO ATENDIMENTO(CPF_veterinario,Id_prontuario,Data,Diagnostico,Tipo,Peso)
 VALUES(vet,pr,CURRENT_DATE,'Teste','consulta',5) RETURNING Id INTO b;
 UPDATE ATENDIMENTO SET Peso=3 WHERE Id=a;
 SELECT Peso INTO atual FROM PRONTUARIO WHERE Id=pr;
 ASSERT atual=5, 'Empate deve usar maior Id';
 UPDATE ATENDIMENTO SET Data=CURRENT_DATE-1 WHERE Id=b;
 SELECT Peso INTO atual FROM PRONTUARIO WHERE Id=pr;
 ASSERT atual=3, 'Correção retroativa deve recuperar medição mais recente';
 UPDATE ATENDIMENTO SET Peso=NULL WHERE Id=a;
 SELECT Peso INTO atual FROM PRONTUARIO WHERE Id=pr;
 ASSERT atual=5, 'Peso nulo deve recuperar medição anterior';
 INSERT INTO ATENDIMENTO(CPF_veterinario,Id_prontuario,Data,Diagnostico,Tipo,Peso)
 VALUES(vet,pr,CURRENT_DATE-2,'Teste','consulta',2) RETURNING Id INTO c;
 SELECT Peso INTO atual FROM PRONTUARIO WHERE Id=pr;
 ASSERT atual=5, 'Inserção retroativa não deve substituir peso recente';
 DELETE FROM ATENDIMENTO WHERE Id=b;
 SELECT Peso INTO atual FROM PRONTUARIO WHERE Id=pr;
 ASSERT atual=2, 'Exclusão deve recuperar medição anterior';
 DELETE FROM ATENDIMENTO WHERE Id=c;
 SELECT Peso INTO atual FROM PRONTUARIO WHERE Id=pr;
 ASSERT atual IS NULL, 'Última medição excluída deve limpar peso';
END $$;
ROLLBACK;
