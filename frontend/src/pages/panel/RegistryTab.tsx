import { useState, type ReactNode } from "react"
import { HandHeart, Pencil, Plus, Search, Syringe, Trash2, UserRound } from "lucide-react"
import { AsyncForm } from "@/components/AsyncForm"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Confirm, EmptyState, Field, MaskedInput, Modal, SelectField, attempt, invalid } from "@/components/common"
import { applyMask, especieLabel } from "@/lib/format"
import { useDb } from "@/store/db"
import type { Adotante, Doador, EspecieAlvo, Vacina } from "@/types/db"

/**
 * Cadastros gerais da plataforma (ADOTANTE, DOADOR e VACINA): não pertencem a
 * um abrigo, mas são mantidos pela equipe. Exclusões com histórico são barradas
 * pelo banco (ON DELETE RESTRICT) e a mensagem explica o motivo.
 */
export function RegistryTab() {
  const { db } = useDb()
  const [busca, setBusca] = useState("")
  const termo = busca.trim().toLowerCase()
  const casa = (...campos: (string | null)[]) => !termo || campos.some((c) => c?.toLowerCase().includes(termo))

  const adotantes = db.adotante.filter((a) => casa(a.nome, a.email, a.cpf)).sort((a, b) => a.nome.localeCompare(b.nome))
  const doadores = db.doador.filter((d) => casa(d.nome, d.email, d.documento)).sort((a, b) => a.nome.localeCompare(b.nome))
  const vacinas = db.vacina.filter((v) => casa(v.nome)).sort((a, b) => a.nome.localeCompare(b.nome))

  return (
    <div className="grid gap-6">
      <div className="relative max-w-md">
        <Search className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" />
        <Input value={busca} onChange={(e) => setBusca(e.target.value)} placeholder="Buscar por nome, e-mail ou documento" className="pl-9" aria-label="Buscar cadastros" />
      </div>

      <div className="grid gap-6 xl:grid-cols-3">
        <Section
          icon={<UserRound className="size-5 text-primary" />}
          title="Adotantes"
          count={adotantes.length}
          action={<AdopterDialog trigger={<Button size="sm"><Plus /> Novo</Button>} />}
        >
          {adotantes.map((a) => {
            const pedidos = db.pedido_adocao.filter((p) => p.cpf_adotante === a.cpf).length
            return (
              <Row
                key={a.cpf}
                nome={a.nome}
                badge={pedidos > 0 && <Badge variant="secondary">{pedidos} pedido(s)</Badge>}
                detalhe={`CPF ${applyMask("cpf", a.cpf)} · ${a.email}`}
              >
                <AdopterDialog adotante={a} trigger={<Button variant="ghost" size="icon-sm" aria-label={`Editar ${a.nome}`}><Pencil /></Button>} />
                <RemoveButton
                  nome={a.nome}
                  description={pedidos > 0 ? "Este adotante tem pedidos de adoção, que são histórico: o banco não permitirá a exclusão." : "O cadastro do adotante será removido."}
                  remover={(actions) => actions.removerAdotante(a.cpf)}
                  sucesso="Adotante excluído."
                />
              </Row>
            )
          })}
        </Section>

        <Section
          icon={<HandHeart className="size-5 text-primary" />}
          title="Doadores"
          count={doadores.length}
          action={<DonorDialog trigger={<Button size="sm"><Plus /> Novo</Button>} />}
        >
          {doadores.map((d) => {
            const doacoes = db.doacao.filter((x) => x.documento_doador === d.documento).length
            return (
              <Row
                key={d.documento}
                nome={d.nome}
                badge={doacoes > 0 && <Badge variant="secondary">{doacoes} doação(ões)</Badge>}
                detalhe={[applyMask("documento", d.documento), d.email].filter(Boolean).join(" · ")}
              >
                <DonorDialog doador={d} trigger={<Button variant="ghost" size="icon-sm" aria-label={`Editar ${d.nome}`}><Pencil /></Button>} />
                <RemoveButton
                  nome={d.nome}
                  description={doacoes > 0 ? "As doações já registradas são mantidas e passam a constar como anônimas." : "O cadastro do doador será removido."}
                  remover={(actions) => actions.removerDoador(d.documento)}
                  sucesso="Doador excluído."
                />
              </Row>
            )
          })}
        </Section>

        <Section
          icon={<Syringe className="size-5 text-primary" />}
          title="Vacinas"
          count={vacinas.length}
          action={<VaccineCatalogDialog trigger={<Button size="sm"><Plus /> Nova</Button>} />}
        >
          {vacinas.map((v) => {
            const aplicacoes = db.aplicacao.filter((x) => x.id_vacina === v.id).length
            return (
              <Row
                key={v.id}
                nome={v.nome}
                badge={<Badge variant="secondary">{especieLabel[v.especie_alvo]}</Badge>}
                detalhe={aplicacoes > 0 ? `${aplicacoes} aplicação(ões) registrada(s)` : "Nenhuma aplicação"}
              >
                <VaccineCatalogDialog vacina={v} trigger={<Button variant="ghost" size="icon-sm" aria-label={`Editar ${v.nome}`}><Pencil /></Button>} />
                <RemoveButton
                  nome={v.nome}
                  description={aplicacoes > 0 ? "Esta vacina já foi aplicada: o banco não permitirá a exclusão para preservar o histórico." : "A vacina sairá do catálogo."}
                  remover={(actions) => actions.removerVacina(v.id)}
                  sucesso="Vacina excluída."
                />
              </Row>
            )
          })}
        </Section>
      </div>
    </div>
  )
}

/* ------------------------------------------------------------------ */

function Section({ icon, title, count, action, children }: { icon: ReactNode; title: string; count: number; action: ReactNode; children: ReactNode[] }) {
  return (
    <section className="grid content-start gap-4 rounded-3xl bg-card p-4 ring-1 ring-border shadow-sm shadow-primary/5 sm:p-5">
      <div className="flex items-center justify-between gap-2">
        <h2 className="flex items-center gap-2 text-lg font-semibold">
          {icon} {title} <span className="text-sm font-normal text-muted-foreground">({count})</span>
        </h2>
        {action}
      </div>
      {children.length === 0 ? <EmptyState icon={icon} title="Nenhum registro encontrado" /> : <ul className="grid gap-1.5">{children}</ul>}
    </section>
  )
}

function Row({ nome, badge, detalhe, children }: { nome: string; badge?: ReactNode; detalhe: string; children: ReactNode }) {
  return (
    <li className="flex items-center gap-3 rounded-2xl p-2 transition-colors hover:bg-muted/60">
      <div className="grid min-w-0 flex-1 gap-0.5">
        <div className="flex flex-wrap items-center gap-2">
          <span className="truncate font-medium">{nome}</span>
          {badge}
        </div>
        <span className="truncate text-xs text-muted-foreground">{detalhe}</span>
      </div>
      <div className="flex shrink-0">{children}</div>
    </li>
  )
}

type Actions = ReturnType<typeof useDb>["actions"]

function RemoveButton({ nome, description, remover, sucesso }: { nome: string; description: string; remover: (a: Actions) => Promise<unknown>; sucesso: string }) {
  const { actions } = useDb()
  return (
    <Confirm
      title={`Excluir ${nome}?`}
      description={description}
      confirmLabel="Excluir"
      onConfirm={() => attempt(() => remover(actions), sucesso)}
      trigger={<Button variant="ghost" size="icon-sm" aria-label={`Excluir ${nome}`}><Trash2 /></Button>}
    />
  )
}

function FormButtons({ close, novo }: { close: () => void; novo: boolean }) {
  return (
    <div className="flex justify-end gap-2 sm:col-span-2">
      <Button type="button" variant="ghost" onClick={close}>Cancelar</Button>
      <Button type="submit">{novo ? "Cadastrar" : "Salvar"}</Button>
    </div>
  )
}

/* ---- ADOTANTE ---------------------------------------------------- */

function AdopterDialog({ trigger, adotante }: { trigger: ReactNode; adotante?: Adotante }) {
  return (
    <Modal trigger={trigger} title={adotante ? "Editar adotante" : "Novo adotante"} description="O e-mail é único na plataforma (sem diferenciar maiúsculas).">
      {(close) => <AdopterForm adotante={adotante} close={close} />}
    </Modal>
  )
}

function AdopterForm({ adotante, close }: { adotante?: Adotante; close: () => void }) {
  const { actions } = useDb()
  const [f, setF] = useState<Adotante>(adotante ?? { cpf: "", nome: "", email: "", telefone: "" })
  const set = <K extends keyof Adotante>(k: K, v: Adotante[K]) => setF((s) => ({ ...s, [k]: v }))
  async function submit(e: React.FormEvent) {
    e.preventDefault()
    if (f.cpf.length !== 11) return invalid("Informe o CPF com 11 dígitos.")
    if (f.telefone.length < 10) return invalid("Informe o telefone com DDD.")
    const dados = { ...f, nome: f.nome.trim(), email: f.email.trim() }
    const ok = await attempt(
      () => (adotante ? actions.atualizarAdotante(dados) : actions.criarAdotante(dados)),
      adotante ? "Adotante atualizado." : "Adotante cadastrado."
    )
    if (ok) close()
  }
  return (
    <AsyncForm onSubmit={submit} className="grid gap-4 sm:grid-cols-2">
      <Field label="CPF" hint={adotante ? "O CPF identifica o cadastro e não pode ser alterado." : undefined}>
        <MaskedInput kind="cpf" required disabled={!!adotante} value={f.cpf} onChange={(v) => set("cpf", v)} />
      </Field>
      <Field label="Telefone">
        <MaskedInput kind="telefone" required value={f.telefone} onChange={(v) => set("telefone", v)} />
      </Field>
      <Field label="Nome" className="sm:col-span-2">
        <Input required maxLength={120} value={f.nome} onChange={(e) => set("nome", e.target.value)} />
      </Field>
      <Field label="E-mail" className="sm:col-span-2">
        <Input type="email" required maxLength={120} value={f.email} onChange={(e) => set("email", e.target.value)} />
      </Field>
      <FormButtons close={close} novo={!adotante} />
    </AsyncForm>
  )
}

/* ---- DOADOR ------------------------------------------------------ */

function DonorDialog({ trigger, doador }: { trigger: ReactNode; doador?: Doador }) {
  return (
    <Modal trigger={trigger} title={doador ? "Editar doador" : "Novo doador"} description="Pessoa física (CPF) ou jurídica (CNPJ).">
      {(close) => <DonorForm doador={doador} close={close} />}
    </Modal>
  )
}

function DonorForm({ doador, close }: { doador?: Doador; close: () => void }) {
  const { actions } = useDb()
  const [f, setF] = useState<Doador>(
    doador ? { ...doador, email: doador.email ?? "", telefone: doador.telefone ?? "" } : { documento: "", nome: "", email: "", telefone: "" }
  )
  const set = <K extends keyof Doador>(k: K, v: Doador[K]) => setF((s) => ({ ...s, [k]: v }))
  async function submit(e: React.FormEvent) {
    e.preventDefault()
    if (![11, 14].includes(f.documento.length)) return invalid("O documento deve ser um CPF (11 dígitos) ou CNPJ (14 dígitos).")
    const dados = { ...f, nome: f.nome.trim(), email: f.email?.trim() || null, telefone: f.telefone || null }
    const ok = await attempt(() => actions.salvarDoador(dados, !doador), doador ? "Doador atualizado." : "Doador cadastrado.")
    if (ok) close()
  }
  return (
    <AsyncForm onSubmit={submit} className="grid gap-4 sm:grid-cols-2">
      <Field label="CPF ou CNPJ" hint={doador ? "O documento identifica o cadastro e não pode ser alterado." : undefined}>
        <MaskedInput kind="documento" required disabled={!!doador} value={f.documento} onChange={(v) => set("documento", v)} />
      </Field>
      <Field label="Telefone" optional>
        <MaskedInput kind="telefone" value={f.telefone ?? ""} onChange={(v) => set("telefone", v)} />
      </Field>
      <Field label="Nome ou razão social" className="sm:col-span-2">
        <Input required maxLength={120} value={f.nome} onChange={(e) => set("nome", e.target.value)} />
      </Field>
      <Field label="E-mail" optional className="sm:col-span-2">
        <Input type="email" maxLength={120} value={f.email ?? ""} onChange={(e) => set("email", e.target.value)} />
      </Field>
      <FormButtons close={close} novo={!doador} />
    </AsyncForm>
  )
}

/* ---- VACINA ------------------------------------------------------ */

function VaccineCatalogDialog({ trigger, vacina }: { trigger: ReactNode; vacina?: Vacina }) {
  return (
    <Modal trigger={trigger} title={vacina ? "Editar vacina" : "Nova vacina"} description="O nome da vacina é único no catálogo.">
      {(close) => <VaccineCatalogForm vacina={vacina} close={close} />}
    </Modal>
  )
}

function VaccineCatalogForm({ vacina, close }: { vacina?: Vacina; close: () => void }) {
  const { actions } = useDb()
  const [nome, setNome] = useState(vacina?.nome ?? "")
  const [especie, setEspecie] = useState<EspecieAlvo>(vacina?.especie_alvo ?? "ambos")
  async function submit(e: React.FormEvent) {
    e.preventDefault()
    if (!nome.trim()) return invalid("Informe o nome da vacina.")
    const ok = await attempt(
      () => actions.salvarVacina({ ...(vacina ? { id: vacina.id } : {}), nome: nome.trim(), especie_alvo: especie }),
      vacina ? "Vacina atualizada." : "Vacina cadastrada."
    )
    if (ok) close()
  }
  return (
    <AsyncForm onSubmit={submit} className="grid gap-4 sm:grid-cols-2">
      <Field label="Nome">
        <Input required maxLength={80} value={nome} onChange={(e) => setNome(e.target.value)} placeholder="Ex.: V10" />
      </Field>
      <Field label="Espécie-alvo" hint={vacina ? "Não pode excluir espécies de animais que já tomaram a vacina." : undefined}>
        <SelectField
          value={especie}
          onChange={setEspecie}
          options={(Object.keys(especieLabel) as EspecieAlvo[]).map((e) => ({ value: e, label: especieLabel[e] }))}
        />
      </Field>
      <FormButtons close={close} novo={!vacina} />
    </AsyncForm>
  )
}
