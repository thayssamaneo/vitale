'use client';

import { useEffect, useState, type FormEvent } from 'react';
import { useAuth } from '@/controllers/AuthController';
import { fetchUserEvaluationHistory } from '@/models/medicalModel';
import {
  contatoEmergenciaSchema,
  formatCEP,
  formatTelefone,
  perfilDadosSchema,
} from '@/models/validation';
import type { AvaliacaoSintomas, ContatoEmergencia } from '@/models/entities';

export function usePerfilController() {
  const { usuario, firebaseUser, updateProfileData, saveEmergencyContacts } =
    useAuth();

  // Estado dos dados pessoais
  const [nome, setNome] = useState(() => usuario?.nome || '');
  const [idade, setIdade] = useState(() => (usuario?.idade ? String(usuario.idade) : ''));
  const [cep, setCep] = useState(() => usuario?.cep || '');
  const [erroPerfil, setErroPerfil] = useState<string | null>(null);
  const [sucessoPerfil, setSucessoPerfil] = useState<string | null>(null);
  const [salvandoPerfil, setSalvandoPerfil] = useState(false);

  // Estado de formulário para adicionar ou editar contato de emergência
  const [formularioContatoAberto, setFormularioContatoAberto] = useState(false);
  const [editandoContatoId, setEditandoContatoId] = useState<string | null>(null);
  const [contatoNome, setContatoNome] = useState('');
  const [contatoTelefone, setContatoTelefone] = useState('');
  const [contatoParentesco, setContatoParentesco] = useState('');
  const [contatoPrincipal, setContatoPrincipal] = useState(false);
  const [erroContato, setErroContato] = useState<string | null>(null);
  const [sucessoContato, setSucessoContato] = useState<string | null>(null);
  const [salvandoContato, setSalvandoContato] = useState(false);

  // Modal de confirmação de exclusão
  const [contatoParaExcluir, setContatoParaExcluir] =
    useState<ContatoEmergencia | null>(null);
  const [excluindoContato, setExcluindoContato] = useState(false);

  // Histórico recente de triagens do usuário
  const [historico, setHistorico] = useState<AvaliacaoSintomas[]>([]);
  const [carregandoHistorico, setCarregandoHistorico] = useState(false);
  const [erroHistorico, setErroHistorico] = useState<string | null>(null);

  useEffect(() => {
    if (usuario) {
      const timer = setTimeout(() => {
        setNome(usuario.nome || '');
        setIdade(usuario.idade ? String(usuario.idade) : '');
        setCep(usuario.cep || '');
      }, 0);
      return () => clearTimeout(timer);
    }
  }, [usuario]);

  useEffect(() => {
    let ativo = true;
    if (!firebaseUser) return;

    const timer = setTimeout(() => {
      if (!ativo) return;
      setCarregandoHistorico(true);
      setErroHistorico(null);

      fetchUserEvaluationHistory(firebaseUser.uid)
        .then((lista) => {
          if (ativo) setHistorico(lista);
        })
        .catch(() => {
          if (ativo) {
            setErroHistorico('Não foi possível carregar suas últimas triagens.');
          }
        })
        .finally(() => {
          if (ativo) setCarregandoHistorico(false);
        });
    }, 0);

    return () => {
      ativo = false;
      clearTimeout(timer);
    };
  }, [firebaseUser]);

  const contatos = usuario?.contatos_emergencia || [];

  async function handleSalvarDadosPessoais(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErroPerfil(null);
    setSucessoPerfil(null);

    const parsed = perfilDadosSchema.safeParse({ nome, idade, cep });
    if (!parsed.success) {
      setErroPerfil(
        parsed.error.issues[0]?.message || 'Confira os dados digitados.'
      );
      return;
    }

    setSalvandoPerfil(true);
    try {
      await updateProfileData({
        nome: parsed.data.nome,
        idade:
          parsed.data.idade && parsed.data.idade.trim() !== ''
            ? Number(parsed.data.idade)
            : undefined,
        cep: parsed.data.cep || '',
      });
      setSucessoPerfil('Seus dados pessoais foram atualizados com sucesso!');
    } catch (error) {
      setErroPerfil(
        error instanceof Error
          ? error.message
          : 'Não foi possível salvar suas alterações.'
      );
    } finally {
      setSalvandoPerfil(false);
    }
  }

  function abrirNovoContato() {
    setEditandoContatoId(null);
    setContatoNome('');
    setContatoTelefone('');
    setContatoParentesco('');
    setContatoPrincipal(contatos.length === 0);
    setErroContato(null);
    setSucessoContato(null);
    setFormularioContatoAberto(true);
  }

  function abrirEdicaoContato(contato: ContatoEmergencia) {
    setEditandoContatoId(contato.id);
    setContatoNome(contato.nome);
    setContatoTelefone(contato.telefone);
    setContatoParentesco(contato.parentesco);
    setContatoPrincipal(contato.principal);
    setErroContato(null);
    setSucessoContato(null);
    setFormularioContatoAberto(true);
  }

  function fecharFormularioContato() {
    setFormularioContatoAberto(false);
    setEditandoContatoId(null);
    setErroContato(null);
  }

  async function handleSalvarContato(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErroContato(null);
    setSucessoContato(null);

    const parsed = contatoEmergenciaSchema.safeParse({
      nome: contatoNome,
      telefone: contatoTelefone,
      parentesco: contatoParentesco,
      principal: contatoPrincipal,
    });

    if (!parsed.success) {
      setErroContato(
        parsed.error.issues[0]?.message || 'Preencha todos os campos do contato.'
      );
      return;
    }

    setSalvandoContato(true);
    try {
      const novoItem: ContatoEmergencia = {
        id: editandoContatoId || `contato_${Date.now()}`,
        nome: parsed.data.nome,
        telefone: parsed.data.telefone,
        parentesco: parsed.data.parentesco,
        principal: parsed.data.principal || contatos.length === 0,
      };

      let novaLista: ContatoEmergencia[];
      if (editandoContatoId) {
        novaLista = contatos.map((c) =>
          c.id === editandoContatoId ? novoItem : c
        );
      } else {
        novaLista = [...contatos, novoItem];
      }

      if (novoItem.principal) {
        novaLista = novaLista.map((c) => ({
          ...c,
          principal: c.id === novoItem.id,
        }));
      }

      await saveEmergencyContacts(novaLista);
      setFormularioContatoAberto(false);
      setEditandoContatoId(null);
      setSucessoContato(
        editandoContatoId
          ? 'Contato atualizado com sucesso!'
          : 'Novo contato de emergência adicionado!'
      );
    } catch (error) {
      setErroContato(
        error instanceof Error
          ? error.message
          : 'Não foi possível salvar o contato agora.'
      );
    } finally {
      setSalvandoContato(false);
    }
  }

  async function handleDefinirPrincipal(contatoId: string) {
    setErroContato(null);
    setSucessoContato(null);
    setSalvandoContato(true);
    try {
      const novaLista = contatos.map((c) => ({
        ...c,
        principal: c.id === contatoId,
      }));
      await saveEmergencyContacts(novaLista);
      setSucessoContato('Contato principal atualizado com sucesso!');
    } catch {
      setErroContato('Não foi possível alterar o contato principal.');
    } finally {
      setSalvandoContato(false);
    }
  }

  async function confirmarExclusaoContato() {
    if (!contatoParaExcluir) return;
    setExcluindoContato(true);
    setErroContato(null);
    setSucessoContato(null);

    try {
      const restante = contatos.filter((c) => c.id !== contatoParaExcluir.id);
      await saveEmergencyContacts(restante);
      setContatoParaExcluir(null);
      setSucessoContato('Contato removido da sua lista.');
    } catch {
      setErroContato('Não foi possível excluir este contato agora.');
    } finally {
      setExcluindoContato(false);
    }
  }

  const iniciais = (usuario?.nome || 'V')
    .split(/\s+/)
    .slice(0, 2)
    .map((p) => p[0]?.toUpperCase() || '')
    .join('');

  return {
    usuario,
    iniciais,
    nome,
    setNome,
    idade,
    setIdade,
    cep,
    setCep: (v: string) => setCep(formatCEP(v)),
    erroPerfil,
    sucessoPerfil,
    salvandoPerfil,
    handleSalvarDadosPessoais,
    contatos,
    formularioContatoAberto,
    editandoContatoId,
    contatoNome,
    setContatoNome,
    contatoTelefone,
    setContatoTelefone: (v: string) => setContatoTelefone(formatTelefone(v)),
    contatoParentesco,
    setContatoParentesco,
    contatoPrincipal,
    setContatoPrincipal,
    erroContato,
    sucessoContato,
    salvandoContato,
    abrirNovoContato,
    abrirEdicaoContato,
    fecharFormularioContato,
    handleSalvarContato,
    handleDefinirPrincipal,
    contatoParaExcluir,
    setContatoParaExcluir,
    excluindoContato,
    confirmarExclusaoContato,
    historico,
    carregandoHistorico,
    erroHistorico,
  };
}
