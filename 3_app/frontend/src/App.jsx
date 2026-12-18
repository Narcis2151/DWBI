import { useEffect, useState } from 'react'
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  BarElement,
  LineElement,
  PointElement,
  ArcElement,
  Tooltip,
  Legend,
} from 'chart.js'
import { Bar, Line, Doughnut } from 'react-chartjs-2'
import './App.css'

ChartJS.register(CategoryScale, LinearScale, BarElement, LineElement, PointElement, ArcElement, Tooltip, Legend)

const API = '/api'
const colors = ['#4f46e5', '#06b6d4', '#f59e0b', '#10b981', '#ef4444']

function SelectField({ name, label, options = [], value, onChange, required = true }) {
  return (
    <label>
      {label}
      <select name={name} value={value} onChange={onChange} required={required}>
        <option value="">Choose...</option>
        {options.map((item) => <option key={item.VALUE ?? item.value} value={item.VALUE ?? item.value}>{item.LABEL ?? item.label}</option>)}
      </select>
    </label>
  )
}

function InputField({ name, label, type = 'text', value, onChange, required = true, ...rest }) {
  return (
    <label>
      {label}
      <input name={name} type={type} value={value} onChange={onChange} required={required} {...rest} />
    </label>
  )
}

function App() {
  const [page, setPage] = useState('dashboard')
  const [entity, setEntity] = useState('countries')
  const [form, setForm] = useState({})
  const [message, setMessage] = useState('')
  const [busy, setBusy] = useState(false)
  const [options, setOptions] = useState({})
  const [reports, setReports] = useState(null)

  async function loadData() {
    try {
      const [optionsResponse, reportsResponse] = await Promise.all([
        fetch(API + '/options'),
        fetch(API + '/reports'),
      ])

      if (optionsResponse.ok) setOptions(await optionsResponse.json())
      if (reportsResponse.ok) setReports(await reportsResponse.json())
    } catch (error) {
      setMessage('Could not connect to the database.')
    }
  }

  useEffect(() => {
    loadData()
  }, [])

  function changeField(event) {
    setForm((old) => ({ ...old, [event.target.name]: event.target.value }))
  }

  function resetForm() {
    setForm({})
    setMessage('')
  }

  async function submit(event) {
    event.preventDefault()
    setBusy(true)
    setMessage('')

    try {
      const response = await fetch(API + '/oltp/' + entity, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(form),
      })
      const result = await response.json().catch(() => ({}))
      if (!response.ok) throw new Error(result.message || 'Save failed.')
      setMessage('Saved successfully.')
      setForm({})
      loadData()
    } catch (error) {
      setMessage(error.message)
    } finally {
      setBusy(false)
    }
  }

  async function runEtl() {
    setBusy(true)
    setMessage('')
    try {
      const response = await fetch(API + '/etl/run', { method: 'POST' })
      const result = await response.json().catch(() => ({}))
      if (!response.ok) throw new Error(result.message || 'ETL could not be started.')
      setMessage('Data warehouse updated successfully.')
      loadData()
    } catch (error) {
      setMessage(error.message)
    } finally {
      setBusy(false)
    }
  }

  function renderForm() {
    if (entity === 'countries') return <><InputField name="countryName" label="Country Name" value={form.countryName || ''} onChange={changeField} /><InputField name="isoCode" label="ISO Code" value={form.isoCode || ''} onChange={changeField} maxLength="2" /></>
    if (entity === 'cities') return <><SelectField name="countryId" label="Country" options={options.countries} value={form.countryId || ''} onChange={changeField} /><InputField name="cityName" label="City Name" value={form.cityName || ''} onChange={changeField} /></>
    if (entity === 'locations') return <><SelectField name="cityId" label="City" options={options.cities} value={form.cityId || ''} onChange={changeField} /><InputField name="locationName" label="Location Name" value={form.locationName || ''} onChange={changeField} /><InputField name="address" label="Address" value={form.address || ''} onChange={changeField} /><InputField name="latitude" label="Latitude" type="number" step="0.000001" value={form.latitude || ''} onChange={changeField} /><InputField name="longitude" label="Longitude" type="number" step="0.000001" value={form.longitude || ''} onChange={changeField} /></>
    if (entity === 'roles') return <InputField name="roleName" label="Role Name" value={form.roleName || ''} onChange={changeField} />
    if (entity === 'teams') return <InputField name="teamName" label="Team Name" value={form.teamName || ''} onChange={changeField} />
    if (entity === 'users') return <><SelectField name="roleId" label="Role" options={options.roles} value={form.roleId || ''} onChange={changeField} /><SelectField name="teamId" label="Team" options={options.teams} value={form.teamId || ''} onChange={changeField} required={false} /><InputField name="username" label="Username" value={form.username || ''} onChange={changeField} /><InputField name="email" label="Email" type="email" value={form.email || ''} onChange={changeField} /><InputField name="passwordHash" label="Password" type="password" value={form.passwordHash || ''} onChange={changeField} /></>
    if (entity === 'events') return <><InputField name="eventName" label="Event Name" value={form.eventName || ''} onChange={changeField} /><label>Description<textarea name="description" value={form.description || ''} onChange={changeField} /></label><InputField name="startTime" label="Start Time" type="datetime-local" value={form.startTime || ''} onChange={changeField} /><InputField name="endTime" label="End Time" type="datetime-local" value={form.endTime || ''} onChange={changeField} /></>
    if (entity === 'categories') return <InputField name="categoryName" label="Category Name" value={form.categoryName || ''} onChange={changeField} />
    if (entity === 'difficulties') return <><InputField name="levelName" label="Level Name" value={form.levelName || ''} onChange={changeField} /><InputField name="basePoints" label="Base Points" type="number" value={form.basePoints || ''} onChange={changeField} /></>
    if (entity === 'questions') return <><SelectField name="eventId" label="Event" options={options.events} value={form.eventId || ''} onChange={changeField} /><SelectField name="locationId" label="Location" options={options.locations} value={form.locationId || ''} onChange={changeField} /><SelectField name="difficultyId" label="Difficulty" options={options.difficulties} value={form.difficultyId || ''} onChange={changeField} /><SelectField name="categoryId" label="Category" options={options.categories} value={form.categoryId || ''} onChange={changeField} /><label>Question Text<textarea name="questionText" value={form.questionText || ''} onChange={changeField} required /></label><InputField name="correctAnswer" label="Correct Answer" value={form.correctAnswer || ''} onChange={changeField} /></>
    if (entity === 'hints') return <><SelectField name="questionId" label="Question" options={options.questions} value={form.questionId || ''} onChange={changeField} /><label>Hint Text<textarea name="hintText" value={form.hintText || ''} onChange={changeField} required /></label><InputField name="penaltyPercent" label="Penalty (%)" type="number" value={form.penaltyPercent || 10} onChange={changeField} /></>
    if (entity === 'participations') return <><SelectField name="teamId" label="Team" options={options.teams} value={form.teamId || ''} onChange={changeField} /><SelectField name="eventId" label="Event" options={options.events} value={form.eventId || ''} onChange={changeField} /></>
    if (entity === 'hintUsages') return <><SelectField name="teamId" label="Team" options={options.teams} value={form.teamId || ''} onChange={changeField} /><SelectField name="hintId" label="Hint" options={options.hints} value={form.hintId || ''} onChange={changeField} /><InputField name="pointsDeducted" label="Points Deducted" type="number" value={form.pointsDeducted || 0} onChange={changeField} /></>
    if (entity === 'answers') return <><SelectField name="teamId" label="Team" options={options.teams} value={form.teamId || ''} onChange={changeField} /><SelectField name="questionId" label="Question" options={options.questions} value={form.questionId || ''} onChange={changeField} /><InputField name="givenAnswer" label="Given Answer" value={form.givenAnswer || ''} onChange={changeField} /><label>Correct<select name="isCorrect" value={form.isCorrect || 'N'} onChange={changeField}><option value="N">No</option><option value="Y">Yes</option></select></label><InputField name="pointsAwarded" label="Points" type="number" value={form.pointsAwarded || 0} onChange={changeField} /></>
    return null
  }

  const monthlyRows = reports?.monthly || []
  const categoryRows = reports?.category || []
  const hintRows = reports?.hints || []
  const teamRows = reports?.teams || []
  const teamSizeRows = reports?.teamsize || []
  const hintLabels = [...new Set(hintRows.map((row) => row.LEVEL_NAME))]
  const summary = reports?.summary || {}

  return (
    <div className="app">
      <aside className="sidebar">
        <div className="brand"><div className="brand-mark">T</div><span>Treasure<span>DW</span></span></div>
        <nav>
          <button className={page === 'dashboard' ? 'active' : ''} onClick={() => setPage('dashboard')}>Dashboard</button>
          <button className={page === 'data' ? 'active' : ''} onClick={() => setPage('data')}>Data Entry</button>
          <button className={page === 'etl' ? 'active' : ''} onClick={() => setPage('etl')}>Warehouse</button>
        </nav>
      </aside>

      <main>
        <header className="topbar">
          <div><p className="eyebrow">Treasure Database</p><h1>{page === 'dashboard' ? 'Reports' : page === 'data' ? 'OLTP Data Entry' : 'Data Warehouse'}</h1></div>
          {page !== 'etl' && <button className="run-button" onClick={runEtl} disabled={busy}>{busy ? 'Updating...' : 'Update Data Warehouse'}</button>}
        </header>

        {message && page !== 'data' && <p className="global-message">{message}</p>}

        {page === 'dashboard' && (
          <section>
            <div className="cards">
              <div className="card stat"><span>Total Answers</span><strong>{summary.TOTAL_ANSWERS ?? '—'}</strong><small>In the warehouse</small></div>
              <div className="card stat"><span>Teams</span><strong>{summary.TEAM_COUNT ?? '—'}</strong><small>Registered</small></div>
              <div className="card stat"><span>Events</span><strong>{summary.EVENT_COUNT ?? '—'}</strong><small>In the warehouse</small></div>
              <div className="card stat"><span>Correct Rate</span><strong>{summary.CORRECT_RATE == null ? '—' : `${summary.CORRECT_RATE}%`}</strong><small>All answers</small></div>
            </div>

            {!reports && <p className="loading">Loading reports from Oracle...</p>}

            {reports && <div className="chart-grid">
              <article className="chart-card"><h2>Answers Over Time</h2><div className="chart-box"><Line data={{ labels: monthlyRows.map((row) => row.MONTH_KEY), datasets: [{ label: 'Total Answers', data: monthlyRows.map((row) => row.TOTAL_ANSWERS), borderColor: '#4f46e5', tension: .3 }, { label: 'Correct Answers', data: monthlyRows.map((row) => row.CORRECT_ANSWERS), borderColor: '#10b981', tension: .3 }] }} options={{ responsive: true, maintainAspectRatio: false }} /></div></article>
              <article className="chart-card"><h2>Correct Rate by Difficulty</h2><div className="chart-box"><Bar data={{ labels: categoryRows.map((row) => row.LEVEL_NAME), datasets: [{ label: 'Correct Rate (%)', data: categoryRows.map((row) => row.CORRECT_RATE), backgroundColor: colors }] }} options={{ responsive: true, maintainAspectRatio: false }} /></div></article>
              <article className="chart-card"><h2>Hints Comparison</h2><div className="chart-box"><Bar data={{ labels: hintLabels, datasets: [{ label: 'With Hints', data: hintLabels.map((name) => hintRows.find((row) => row.LEVEL_NAME === name && row.HINT_GROUP === 'WITH HINTS')?.CORRECT_RATE ?? 0), backgroundColor: '#f59e0b' }, { label: 'No Hints', data: hintLabels.map((name) => hintRows.find((row) => row.LEVEL_NAME === name && row.HINT_GROUP === 'NO HINTS')?.CORRECT_RATE ?? 0), backgroundColor: '#4f46e5' }] }} options={{ responsive: true, maintainAspectRatio: false }} /></div></article>
              <article className="chart-card"><h2>Top Teams</h2><div className="chart-box"><Doughnut data={{ labels: teamRows.map((row) => row.TEAM_NAME), datasets: [{ data: teamRows.map((row) => row.NET_POINTS), backgroundColor: colors }] }} options={{ responsive: true, maintainAspectRatio: false }} /></div></article>
              <article className="chart-card wide"><h2>Participations by Team Size</h2><div className="chart-box"><Bar data={{ labels: teamSizeRows.map((row) => row.SIZE_BAND), datasets: [{ label: 'Participations', data: teamSizeRows.map((row) => row.PARTICIPATIONS), backgroundColor: '#06b6d4' }] }} options={{ responsive: true, maintainAspectRatio: false }} /></div></article>
            </div>}
          </section>
        )}

        {page === 'data' && (
          <section className="data-page">
            <aside className="entity-list">
              {[['countries','Countries'],['cities','Cities'],['locations','Locations'],['roles','Roles'],['teams','Teams'],['users','Users'],['events','Events'],['categories','Categories'],['difficulties','Difficulties'],['questions','Questions'],['hints','Hints'],['participations','Participations'],['hintUsages','Hint Usages'],['answers','Team Answers']].map(([key,label]) => <button key={key} className={entity === key ? 'active' : ''} onClick={() => { setEntity(key); resetForm() }}>{label}</button>)}
            </aside>
            <form className="data-form" onSubmit={submit}>
              <div className="form-header">
                <h2>Add {entity === 'answers' ? 'Team Answer' : entity.replaceAll('_',' ')}</h2>
                <div className="form-actions">
                  <button type="button" className="secondary" onClick={resetForm}>Clear</button>
                  <button type="submit" disabled={busy}>Save</button>
                </div>
              </div>
              {renderForm()}
              {message && <p className="message">{message}</p>}
            </form>
          </section>
        )}

        {page === 'etl' && (
          <section className="etl-page">
            <div className="etl-card"><div className="etl-icon">↻</div><h2>Update Data Warehouse</h2><p>Runs <code>treasure_dw.run_etl</code> to load new OLTP records into the warehouse.</p><button className="run-button" onClick={runEtl} disabled={busy}>{busy ? 'Running...' : 'Run ETL'}</button>{message && <p className="message">{message}</p>}</div>
          </section>
        )}
      </main>
    </div>
  )
}

export default App
