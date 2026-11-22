import { render, screen } from '@testing-library/react'
import Home from '../app/page'

describe('Home', () => {
  it('renders the status message', () => {
    render(<Home />)
    expect(screen.getByText('status: healthy')).toBeInTheDocument()
  })
})
