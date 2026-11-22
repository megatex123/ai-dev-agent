import { render, screen } from '@testing-library/react'
import { describe, it, expect } from 'vitest'
import App from './App'

describe('App', () => {
  it('renders the status message', () => {
    render(<App />)
    expect(screen.getByText('status: healthy')).toBeInTheDocument()
  })
})
