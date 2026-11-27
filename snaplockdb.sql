-- --------------------------------------------------------
-- Servidor:                     127.0.0.1
-- Versão do servidor:           12.1.2-MariaDB - MariaDB Server
-- OS do Servidor:               Win64
-- HeidiSQL Versão:              12.11.0.7065
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Copiando estrutura do banco de dados para snaplock_db
CREATE DATABASE IF NOT EXISTS `snaplock_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci */;
USE `snaplock_db`;

-- Copiando estrutura para tabela snaplock_db.alteracao_email_token
CREATE TABLE IF NOT EXISTS `alteracao_email_token` (
  `id_alteracao` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` int(11) NOT NULL,
  `novo_email` varchar(150) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expira_em` datetime NOT NULL,
  `enviado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `usado_em` datetime DEFAULT NULL,
  PRIMARY KEY (`id_alteracao`),
  KEY `idx_alteracao_email_usuario` (`id_usuario`),
  KEY `idx_alteracao_email_token` (`token_hash`),
  CONSTRAINT `fk_alteracao_email_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.amizade
CREATE TABLE IF NOT EXISTS `amizade` (
  `id_amizade` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_1` int(11) NOT NULL,
  `id_usuario_2` int(11) NOT NULL,
  `status` enum('pendente','aceito','recusado') NOT NULL DEFAULT 'pendente',
  `data_solicitacao` datetime NOT NULL DEFAULT current_timestamp(),
  `data_resposta` datetime DEFAULT NULL,
  PRIMARY KEY (`id_amizade`),
  UNIQUE KEY `uq_amizade` (`id_usuario_1`,`id_usuario_2`),
  KEY `fk_amizade_usuario2` (`id_usuario_2`),
  KEY `idx_amizade_status` (`status`),
  CONSTRAINT `fk_amizade_usuario1` FOREIGN KEY (`id_usuario_1`) REFERENCES `usuario` (`id_usuario`),
  CONSTRAINT `fk_amizade_usuario2` FOREIGN KEY (`id_usuario_2`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.cadastro_email_verificacao
CREATE TABLE IF NOT EXISTS `cadastro_email_verificacao` (
  `id_verificacao` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `username` varchar(30) NOT NULL,
  `email` varchar(150) NOT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `data_nascimento` date NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expira_em` datetime NOT NULL,
  `tentativas` int(11) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `verificado_em` datetime DEFAULT NULL,
  PRIMARY KEY (`id_verificacao`),
  KEY `idx_cadastro_verificacao_email` (`email`),
  KEY `idx_cadastro_verificacao_token` (`token_hash`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.curtida
CREATE TABLE IF NOT EXISTS `curtida` (
  `id_usuario` int(11) NOT NULL,
  `id_foto` int(11) NOT NULL,
  `data_curtida` datetime DEFAULT NULL,
  `data_hora` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_usuario`,`id_foto`),
  KEY `fk_curtida_foto` (`id_foto`),
  CONSTRAINT `fk_curtida_foto` FOREIGN KEY (`id_foto`) REFERENCES `foto` (`id_foto`),
  CONSTRAINT `fk_curtida_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.denuncia
CREATE TABLE IF NOT EXISTS `denuncia` (
  `id_foto` int(11) NOT NULL,
  `quantidade_denuncias` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_foto`),
  CONSTRAINT `fk_denuncia_foto` FOREIGN KEY (`id_foto`) REFERENCES `foto` (`id_foto`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.denuncia_detalhe
CREATE TABLE IF NOT EXISTS `denuncia_detalhe` (
  `id_denuncia` int(11) NOT NULL AUTO_INCREMENT,
  `id_foto` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `motivo` text NOT NULL,
  `data_denuncia` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_denuncia`),
  UNIQUE KEY `uq_denuncia_detalhe_foto_usuario` (`id_foto`,`id_usuario`),
  KEY `idx_denuncia_detalhe_usuario` (`id_usuario`),
  CONSTRAINT `fk_denuncia_detalhe_foto` FOREIGN KEY (`id_foto`) REFERENCES `foto` (`id_foto`),
  CONSTRAINT `fk_denuncia_detalhe_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.dump_visibilidade
CREATE TABLE IF NOT EXISTS `dump_visibilidade` (
  `id_usuario` int(11) NOT NULL,
  `ano` int(11) NOT NULL,
  `mes` int(11) NOT NULL,
  `visivel` tinyint(1) NOT NULL DEFAULT 0,
  `capa_url` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id_usuario`,`ano`,`mes`),
  CONSTRAINT `fk_dump_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.foto
CREATE TABLE IF NOT EXISTS `foto` (
  `id_foto` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` int(11) NOT NULL,
  `midia_url` varchar(255) NOT NULL,
  `legenda` text DEFAULT NULL,
  `filtro_aplicado` varchar(50) DEFAULT NULL,
  `data_postagem` datetime NOT NULL DEFAULT current_timestamp(),
  `proporcao` double DEFAULT NULL,
  `ativa` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_foto`),
  KEY `idx_foto_usuario_data` (`id_usuario`,`data_postagem`),
  CONSTRAINT `fk_foto_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.moderacao_conteudo
CREATE TABLE IF NOT EXISTS `moderacao_conteudo` (
  `id_registro` int(11) NOT NULL AUTO_INCREMENT,
  `id_foto` int(11) DEFAULT NULL,
  `id_usuario_reportado` int(11) DEFAULT NULL,
  `tipo_infracao` varchar(100) NOT NULL,
  `conteudo_flagrado` text DEFAULT NULL,
  `data_deteccao` datetime NOT NULL DEFAULT current_timestamp(),
  `acao_tomada` varchar(100) DEFAULT NULL,
  `score_confianca` decimal(5,2) DEFAULT NULL COMMENT 'Ex: 0.92 = 92% de certeza que é ofensivo (retornado pela IA)',
  `origem_deteccao` enum('lista_palavras','ia_externa','denuncia_usuario') DEFAULT 'ia_externa',
  PRIMARY KEY (`id_registro`),
  KEY `fk_moderacao_foto` (`id_foto`),
  KEY `fk_moderacao_usuario` (`id_usuario_reportado`),
  KEY `idx_moderacao_origem` (`origem_deteccao`,`score_confianca`),
  CONSTRAINT `fk_moderacao_foto` FOREIGN KEY (`id_foto`) REFERENCES `foto` (`id_foto`) ON DELETE SET NULL,
  CONSTRAINT `fk_moderacao_usuario` FOREIGN KEY (`id_usuario_reportado`) REFERENCES `usuario` (`id_usuario`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


-- Copiando estrutura para tabela snaplock_db.recuperacao_senha
CREATE TABLE IF NOT EXISTS `recuperacao_senha` (
  `id_recuperacao` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expira_em` datetime NOT NULL,
  `enviado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `usado_em` datetime DEFAULT NULL,
  PRIMARY KEY (`id_recuperacao`),
  KEY `idx_recuperacao_usuario` (`id_usuario`),
  KEY `idx_recuperacao_token` (`token_hash`),
  CONSTRAINT `fk_recuperacao_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Copiando estrutura para tabela snaplock_db.usuario
CREATE TABLE IF NOT EXISTS `usuario` (
  `id_usuario` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `username` varchar(30) NOT NULL,
  `email` varchar(150) NOT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `foto_perfil` varchar(255) DEFAULT NULL,
  `data_nascimento` date NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `data_criacao` datetime NOT NULL DEFAULT current_timestamp(),
  `biografia` varchar(255) DEFAULT NULL,
  `email_ativo` varchar(150) GENERATED ALWAYS AS (case when `ativo` = 1 then `email` else NULL end) STORED,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `uq_usuario_email_ativo` (`email_ativo`),
  KEY `idx_usuario_ativo` (`ativo`)
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;


/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
