-- Esquema do banco do Meus Lembretes (ADR 0003, docs/BANCO-DE-DADOS.md).
-- Roda inteiro toda vez que o app abre: tudo com IF NOT EXISTS, e tabela nova no fim.
-- Coluna nova numa tabela que já existe: na CREATE TABLE e também na lista
-- colunasNovas de lib/plataforma/banco/banco.dart.
-- O app separa os comandos pelo ponto e vírgula: nunca use um dentro de texto.

-- Um lembrete. Data e hora no relógio de parede, sem fuso (AAAA-MM-DD e HH:MM),
-- e os instantes como AAAA-MM-DDTHH:MM:SS. AUTOINCREMENT: o id de um lembrete
-- excluído nunca volta a ser usado, porque o aviso agendado é marcado com ele (#8).
CREATE TABLE IF NOT EXISTS Lembrete
(
    Id          INTEGER NOT NULL CONSTRAINT PK_Lembrete PRIMARY KEY AUTOINCREMENT,
    Titulo      TEXT    NOT NULL CHECK (trim(Titulo) <> ''),
    Nota        TEXT,
    Data        TEXT,   -- NULL: tarefa sem data
    Hora        TEXT,   -- NULL: o dia todo
    ConcluidoEm TEXT,   -- NULL: pendente
    AdiadoPara  TEXT,   -- o "Adiar 10 min" da notificação (#8); NULL: na hora marcada
    Repeticao   TEXT,   -- dia, semana:1,3, mes:31 ou ano:02-29 (#9); NULL: não repete
    Origem      INTEGER, -- na vez feita de um que se repete, o Id dele (#38); NULL: não é
    CriadoEm    TEXT    NOT NULL,
    CHECK (Hora IS NULL OR Data IS NOT NULL)
);
